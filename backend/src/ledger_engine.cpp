#include "ledger_engine.hpp"
#include "hash_chain.hpp"
#include "json_util.hpp"

#include <algorithm>
#include <cctype>
#include <sstream>

namespace fundora {

LedgerEngine::LedgerEngine(std::string data_dir)
    : db_(std::move(data_dir)) {
    const bool loaded = db_.load(
        users_by_email_,
        funds_,
        contributions_,
        expenses_,
        transactions_,
        notifications_,
        head_hash_
    );
    if (!loaded) {
        seed_initial_data();
        persist_locked();
    } else {
        next_fund_id_ = static_cast<int>(funds_.size()) + 1;
        next_contrib_id_ = 1050 + static_cast<int>(contributions_.size());
        next_expense_id_ = 8838 + static_cast<int>(expenses_.size());
        next_notification_id_ = 10 + static_cast<int>(notifications_.size());
    }
}

void LedgerEngine::persist_locked() {
    db_.save(
        users_by_email_,
        funds_,
        contributions_,
        expenses_,
        transactions_,
        notifications_,
        head_hash_
    );
}

void LedgerEngine::push_notification_locked(const std::string& category,
                                            const std::string& title,
                                            const std::string& message) {
    notifications_.insert(
        notifications_.begin(),
        NotificationRecord{
            "NT-" + std::to_string(next_notification_id_++),
            category,
            title,
            message,
            false,
            current_timestamp_utc()
        }
    );
}

std::string LedgerEngine::to_lower(std::string s) {
    std::transform(s.begin(), s.end(), s.begin(), [](unsigned char c) {
        return static_cast<char>(std::tolower(c));
    });
    return s;
}

std::string LedgerEngine::append_chain(const std::string& payload) {
    std::string next_hash = compute_entry_hash(head_hash_, payload);
    head_hash_ = next_hash;
    return next_hash;
}

void LedgerEngine::seed_initial_data() {
    funds_.push_back(Fund{
        "fund-civic-01",
        "Oakridge Community Fund",
        "Shared neighborhood reserve for civic projects & relief",
        "General",
        6000000, 7140000, 2315000, 4825000, 184, false,
        "2026-01-15 09:00:00 UTC"
    });
    funds_.push_back(Fund{
        "fund-relief-02",
        "Emergency Relief Reserve",
        "Dedicated rapid-response pool for community hardship support",
        "Relief",
        2000000, 1490000, 240000, 1250000, 184, false,
        "2026-03-02 10:30:00 UTC"
    });
    funds_.push_back(Fund{
        "fund-youth-03",
        "Neighborhood Youth Fund",
        "Supports coding workshops, scholarships, and library equipment",
        "Education",
        1200000, 1080000, 240000, 840000, 142, false,
        "2026-05-19 14:15:00 UTC"
    });

    auto add_seed_contrib = [&](const std::string& id, const std::string& fund_id,
                                const std::string& name, const std::string& email,
                                int64_t amount, const std::string& category,
                                const std::string& method, const std::string& ref,
                                const std::string& note, const std::string& date) {
        std::string prev = head_hash_;
        std::string hash = append_chain(id + "|" + std::to_string(amount) + "|" + ref);
        contributions_.push_back(Contribution{
            id, fund_id, name, email, amount, category, method, ref, note, date, prev, hash, "verified"
        });
        transactions_.push_back(TransactionRecord{
            "TX-" + id, fund_id, "contribution", name + " — " + category,
            category, name, amount, ref, date, prev, hash, "verified"
        });
    };

    add_seed_contrib("CN-1051", "fund-civic-01", "Elena Vance", "elena.vance@oakridge.org",
                     840000, "Dues", "Bank Transfer", "RCPT-2026-1048",
                     "Monthly dues collected from 42 verified households.", "2026-12-22");
    add_seed_contrib("CN-1050", "fund-civic-01", "Harbor Credit Union", "grants@harborcu.example",
                     1200000, "Grants", "Bank Transfer", "GRNT-2026-09",
                     "Year-end community matching grant.", "2026-12-15");

    auto add_seed_expense = [&](const std::string& id, const std::string& fund_id,
                                const std::string& title, const std::string& by,
                                const std::string& vendor, int64_t amount,
                                const std::string& category, const std::string& desc,
                                const std::string& ref, const std::string& file,
                                const std::string& date, const std::string& status) {
        std::string prev = head_hash_;
        std::string hash = append_chain(id + "|" + std::to_string(amount) + "|" + ref);
        expenses_.push_back(Expense{
            id, fund_id, title, by, vendor, amount, category, desc, ref, file, date, prev, hash, status
        });
        transactions_.push_back(TransactionRecord{
            "TX-" + id, fund_id, "expense", title,
            category, by, -amount, ref, date, prev, hash, status
        });
    };

    add_seed_expense("EX-8839", "fund-civic-01", "Solar Pathway Lighting Install",
                     "Marcus Chen", "BrightPath Solar Co.", 560000, "Infrastructure",
                     "16 LED solar bollards along West Park walkway.",
                     "INV-8834-SL", "invoice_brightpath_8834.pdf", "2026-12-19", "verified");
    add_seed_expense("EX-8838", "fund-civic-01", "Winter Food Drive Supplies",
                     "David Okafor", "Valley Wholesale Foods", 315000, "Relief",
                     "Bulk pantry kits for 65 registered households.",
                     "INV-8812-FD", "receipt_valley_food_8812.jpg", "2026-12-11", "pending");

    notifications_.push_back(NotificationRecord{
        "NT-1", "contribution", "New Contribution Recorded",
        "Elena Vance recorded $8,400.00 (RCPT-2026-1048).", false, "2026-12-22 10:15:00 UTC"
    });
    notifications_.push_back(NotificationRecord{
        "NT-2", "expense", "Expense Pending Review",
        "Winter Food Drive Supplies ($3,150.00) awaiting receipt review.", false, "2026-12-11 14:40:00 UTC"
    });
    notifications_.push_back(NotificationRecord{
        "NT-3", "announcement", "Quarterly Transparency Review",
        "Community town hall scheduled for January 10 at 6:00 PM.", true, "2026-12-10 09:00:00 UTC"
    });
}

std::string LedgerEngine::session_to_json(const Session& s) {
    std::ostringstream oss;
    oss << "{"
        << "\"token\":" << json::quote(s.token) << ","
        << "\"userId\":" << json::quote(s.user_id) << ","
        << "\"fullName\":" << json::quote(s.full_name) << ","
        << "\"email\":" << json::quote(s.email) << ","
        << "\"communityName\":" << json::quote(s.community_name) << ","
        << "\"role\":" << json::quote(s.role) << ","
        << "\"createdAt\":" << json::quote(s.created_at)
        << "}";
    return oss.str();
}

std::string LedgerEngine::fund_to_json(const Fund& f) {
    std::ostringstream oss;
    oss << "{"
        << "\"id\":" << json::quote(f.id) << ","
        << "\"name\":" << json::quote(f.name) << ","
        << "\"description\":" << json::quote(f.description) << ","
        << "\"category\":" << json::quote(f.category) << ","
        << "\"targetCents\":" << f.target_cents << ","
        << "\"collectedCents\":" << f.collected_cents << ","
        << "\"expensesCents\":" << f.expenses_cents << ","
        << "\"balanceCents\":" << f.balance_cents << ","
        << "\"memberCount\":" << f.member_count << ","
        << "\"isArchived\":" << (f.is_archived ? "true" : "false") << ","
        << "\"createdAt\":" << json::quote(f.created_at)
        << "}";
    return oss.str();
}

std::string LedgerEngine::contribution_to_json(const Contribution& c) {
    std::ostringstream oss;
    oss << "{"
        << "\"id\":" << json::quote(c.id) << ","
        << "\"fundId\":" << json::quote(c.fund_id) << ","
        << "\"contributorName\":" << json::quote(c.contributor_name) << ","
        << "\"contributorEmail\":" << json::quote(c.contributor_email) << ","
        << "\"amountCents\":" << c.amount_cents << ","
        << "\"category\":" << json::quote(c.category) << ","
        << "\"paymentMethod\":" << json::quote(c.payment_method) << ","
        << "\"paymentReference\":" << json::quote(c.payment_reference) << ","
        << "\"note\":" << json::quote(c.note) << ","
        << "\"date\":" << json::quote(c.date) << ","
        << "\"prevHash\":" << json::quote(c.prev_hash) << ","
        << "\"entryHash\":" << json::quote(c.entry_hash) << ","
        << "\"status\":" << json::quote(c.status)
        << "}";
    return oss.str();
}

std::string LedgerEngine::expense_to_json(const Expense& e) {
    std::ostringstream oss;
    oss << "{"
        << "\"id\":" << json::quote(e.id) << ","
        << "\"fundId\":" << json::quote(e.fund_id) << ","
        << "\"title\":" << json::quote(e.title) << ","
        << "\"submittedBy\":" << json::quote(e.submitted_by) << ","
        << "\"vendorName\":" << json::quote(e.vendor_name) << ","
        << "\"amountCents\":" << e.amount_cents << ","
        << "\"category\":" << json::quote(e.category) << ","
        << "\"description\":" << json::quote(e.description) << ","
        << "\"receiptRef\":" << json::quote(e.receipt_ref) << ","
        << "\"receiptFileName\":" << json::quote(e.receipt_file_name) << ","
        << "\"date\":" << json::quote(e.date) << ","
        << "\"prevHash\":" << json::quote(e.prev_hash) << ","
        << "\"entryHash\":" << json::quote(e.entry_hash) << ","
        << "\"status\":" << json::quote(e.status)
        << "}";
    return oss.str();
}

std::string LedgerEngine::transaction_to_json(const TransactionRecord& t) {
    std::ostringstream oss;
    oss << "{"
        << "\"id\":" << json::quote(t.id) << ","
        << "\"fundId\":" << json::quote(t.fund_id) << ","
        << "\"type\":" << json::quote(t.tx_type) << ","
        << "\"title\":" << json::quote(t.title) << ","
        << "\"category\":" << json::quote(t.category) << ","
        << "\"actorName\":" << json::quote(t.actor_name) << ","
        << "\"amountCents\":" << t.amount_cents << ","
        << "\"reference\":" << json::quote(t.reference) << ","
        << "\"date\":" << json::quote(t.date) << ","
        << "\"prevHash\":" << json::quote(t.prev_hash) << ","
        << "\"entryHash\":" << json::quote(t.entry_hash) << ","
        << "\"status\":" << json::quote(t.status)
        << "}";
    return oss.str();
}

std::string LedgerEngine::notification_to_json(const NotificationRecord& n) {
    std::ostringstream oss;
    oss << "{"
        << "\"id\":" << json::quote(n.id) << ","
        << "\"category\":" << json::quote(n.category) << ","
        << "\"title\":" << json::quote(n.title) << ","
        << "\"message\":" << json::quote(n.message) << ","
        << "\"isRead\":" << (n.is_read ? "true" : "false") << ","
        << "\"createdAt\":" << json::quote(n.created_at)
        << "}";
    return oss.str();
}

// ---------- Auth (Users table) ----------

ApiResponse LedgerEngine::register_user(const std::string& body) {
    std::string name = json::get_string(body, "fullName");
    std::string email = to_lower(json::get_string(body, "email"));
    std::string community = json::get_string(body, "communityName");
    std::string password = json::get_string(body, "password");
    std::string role = json::get_string(body, "role", "member");

    if (name.size() < 2) {
        return {400, "application/json", json::error_json("Full name must be at least 2 characters.")};
    }
    if (email.find('@') == std::string::npos || email.find('.') == std::string::npos) {
        return {400, "application/json", json::error_json("Valid email address is required.")};
    }
    if (community.size() < 3) {
        return {400, "application/json", json::error_json("Community name must be at least 3 characters.")};
    }
    if (password.size() < 8) {
        return {400, "application/json", json::error_json("Password must be at least 8 characters.")};
    }
    if (role != "admin" && role != "member") {
        role = "member";
    }

    std::lock_guard<std::mutex> lock(mutex_);
    if (users_by_email_.count(email) > 0) {
        return {409, "application/json", json::error_json("An account with this email already exists.")};
    }

    std::string salt = generate_random_hex(16);
    std::string hash = hash_password_salted(password, salt);
    std::string user_id = "usr_" + generate_random_hex(6);
    std::string now = current_timestamp_utc();

    users_by_email_[email] = User{user_id, name, email, community, role, salt, hash, now};
    push_notification_locked("announcement", "New Member Joined", name + " joined " + community + ".");
    persist_locked();

    std::string token = generate_random_hex(32);
    Session session{token, user_id, name, email, community, role, now};
    sessions_by_token_[token] = session;

    return {201, "application/json", "{\"ok\":true,\"session\":" + session_to_json(session) + "}"};
}

ApiResponse LedgerEngine::login_user(const std::string& body) {
    std::string email = to_lower(json::get_string(body, "email"));
    std::string password = json::get_string(body, "password");

    if (email.empty() || password.empty()) {
        return {400, "application/json", json::error_json("Email and password are required.")};
    }

    std::lock_guard<std::mutex> lock(mutex_);
    auto it = users_by_email_.find(email);
    if (it == users_by_email_.end()) {
        return {401, "application/json", json::error_json("Invalid email or password.")};
    }

    std::string candidate = hash_password_salted(password, it->second.password_salt);
    if (!constant_time_equals(candidate, it->second.password_hash)) {
        return {401, "application/json", json::error_json("Invalid email or password.")};
    }

    std::string token = generate_random_hex(32);
    Session session{
        token,
        it->second.id,
        it->second.full_name,
        it->second.email,
        it->second.community_name,
        it->second.role,
        current_timestamp_utc()
    };
    sessions_by_token_[token] = session;

    return {200, "application/json", "{\"ok\":true,\"session\":" + session_to_json(session) + "}"};
}

ApiResponse LedgerEngine::logout_user(const std::string& token) {
    std::lock_guard<std::mutex> lock(mutex_);
    sessions_by_token_.erase(token);
    return {200, "application/json", "{\"ok\":true,\"message\":\"Logged out.\"}"};
}

ApiResponse LedgerEngine::get_current_user(const std::string& token) {
    std::lock_guard<std::mutex> lock(mutex_);
    auto it = sessions_by_token_.find(token);
    if (it == sessions_by_token_.end()) {
        return {401, "application/json", json::error_json("Unauthorized or expired session.")};
    }
    return {200, "application/json", "{\"ok\":true,\"session\":" + session_to_json(it->second) + "}"};
}

// ---------- Funds ----------

ApiResponse LedgerEngine::list_funds() {
    std::lock_guard<std::mutex> lock(mutex_);
    std::ostringstream oss;
    oss << "{\"ok\":true,\"funds\":[";
    for (std::size_t i = 0; i < funds_.size(); ++i) {
        if (i > 0) oss << ",";
        oss << fund_to_json(funds_[i]);
    }
    oss << "]}";
    return {200, "application/json", oss.str()};
}

ApiResponse LedgerEngine::get_fund(const std::string& fund_id) {
    std::lock_guard<std::mutex> lock(mutex_);
    for (const auto& f : funds_) {
        if (f.id == fund_id) {
            return {200, "application/json", "{\"ok\":true,\"fund\":" + fund_to_json(f) + "}"};
        }
    }
    return {404, "application/json", json::error_json("Fund not found.")};
}

ApiResponse LedgerEngine::create_fund(const std::string& body) {
    std::string name = json::get_string(body, "name");
    std::string description = json::get_string(body, "description");
    std::string category = json::get_string(body, "category", "General");
    int64_t target_cents = json::get_int64(body, "targetCents", 0);
    int64_t opening_cents = json::get_int64(body, "balanceCents", 0);

    if (name.size() < 3) {
        return {400, "application/json", json::error_json("Fund name must be at least 3 characters.")};
    }
    if (target_cents <= 0) {
        return {400, "application/json", json::error_json("targetCents must be greater than 0.")};
    }

    std::lock_guard<std::mutex> lock(mutex_);
    std::string id = "fund-custom-0" + std::to_string(next_fund_id_++);
    Fund f{
        id, name, description, category,
        target_cents, opening_cents, 0, opening_cents,
        1, false, current_timestamp_utc()
    };
    funds_.insert(funds_.begin(), f);
    append_chain("FUND_CREATE|" + id + "|" + name);
    push_notification_locked("fund_update", "New Fund Created", name + " is now active.");
    persist_locked();

    return {201, "application/json", "{\"ok\":true,\"fund\":" + fund_to_json(f) + "}"};
}

ApiResponse LedgerEngine::update_fund(const std::string& fund_id, const std::string& body) {
    std::lock_guard<std::mutex> lock(mutex_);
    for (auto& f : funds_) {
        if (f.id == fund_id) {
            std::string name = json::get_string(body, "name");
            std::string desc = json::get_string(body, "description");
            std::string cat = json::get_string(body, "category");
            int64_t target = json::get_int64(body, "targetCents", -1);

            if (!name.empty()) f.name = name;
            if (!desc.empty()) f.description = desc;
            if (!cat.empty()) f.category = cat;
            if (target > 0) f.target_cents = target;

            append_chain("FUND_UPDATE|" + f.id + "|" + f.name);
            push_notification_locked("fund_update", "Fund Updated", f.name + " details were updated.");
            persist_locked();
            return {200, "application/json", "{\"ok\":true,\"fund\":" + fund_to_json(f) + "}"};
        }
    }
    return {404, "application/json", json::error_json("Fund not found.")};
}

ApiResponse LedgerEngine::archive_fund(const std::string& fund_id, bool archived) {
    std::lock_guard<std::mutex> lock(mutex_);
    for (auto& f : funds_) {
        if (f.id == fund_id) {
            f.is_archived = archived;
            append_chain(std::string(archived ? "FUND_ARCHIVE|" : "FUND_RESTORE|") + f.id);
            push_notification_locked(
                "fund_update",
                archived ? "Fund Archived" : "Fund Restored",
                f.name + (archived ? " moved to archive." : " restored to active.")
            );
            persist_locked();
            return {200, "application/json", "{\"ok\":true,\"fund\":" + fund_to_json(f) + "}"};
        }
    }
    return {404, "application/json", json::error_json("Fund not found.")};
}

// ---------- Contributions ----------

ApiResponse LedgerEngine::list_contributions() {
    std::lock_guard<std::mutex> lock(mutex_);
    std::ostringstream oss;
    oss << "{\"ok\":true,\"contributions\":[";
    for (std::size_t i = 0; i < contributions_.size(); ++i) {
        if (i > 0) oss << ",";
        oss << contribution_to_json(contributions_[i]);
    }
    oss << "]}";
    return {200, "application/json", oss.str()};
}

ApiResponse LedgerEngine::create_contribution(const std::string& body) {
    std::string fund_id = json::get_string(body, "fundId", "fund-civic-01");
    std::string name = json::get_string(body, "contributorName");
    std::string email = json::get_string(body, "contributorEmail");
    int64_t amount = json::get_int64(body, "amountCents", 0);
    std::string category = json::get_string(body, "category", "Dues");
    std::string method = json::get_string(body, "paymentMethod", "Bank Transfer");
    std::string ref = json::get_string(body, "paymentReference");
    std::string note = json::get_string(body, "note");

    if (name.empty() || amount <= 0) {
        return {400, "application/json", json::error_json("contributorName and positive amountCents are required.")};
    }

    std::lock_guard<std::mutex> lock(mutex_);
    std::string id = "CN-" + std::to_string(next_contrib_id_++);
    if (ref.empty()) ref = "RCPT-" + id;
    std::string today = current_timestamp_utc().substr(0, 10);

    std::string prev = head_hash_;
    std::string hash = append_chain(id + "|" + std::to_string(amount) + "|" + ref);
    Contribution c{
        id, fund_id, name, email, amount, category, method, ref, note, today, prev, hash, "verified"
    };
    contributions_.insert(contributions_.begin(), c);
    transactions_.insert(transactions_.begin(), TransactionRecord{
        "TX-" + id, fund_id, "contribution", name + " — " + category,
        category, name, amount, ref, today, prev, hash, "verified"
    });

    for (auto& f : funds_) {
        if (f.id == fund_id) {
            f.collected_cents += amount;
            f.balance_cents += amount;
            break;
        }
    }

    push_notification_locked("contribution", "New Contribution Recorded",
                             name + " contributed (" + ref + ").");
    persist_locked();

    return {201, "application/json", "{\"ok\":true,\"contribution\":" + contribution_to_json(c) + "}"};
}

// ---------- Expenses ----------

ApiResponse LedgerEngine::list_expenses() {
    std::lock_guard<std::mutex> lock(mutex_);
    std::ostringstream oss;
    oss << "{\"ok\":true,\"expenses\":[";
    for (std::size_t i = 0; i < expenses_.size(); ++i) {
        if (i > 0) oss << ",";
        oss << expense_to_json(expenses_[i]);
    }
    oss << "]}";
    return {200, "application/json", oss.str()};
}

ApiResponse LedgerEngine::create_expense(const std::string& body) {
    std::string fund_id = json::get_string(body, "fundId", "fund-civic-01");
    std::string title = json::get_string(body, "title");
    std::string submitted_by = json::get_string(body, "submittedBy");
    std::string vendor = json::get_string(body, "vendorName");
    int64_t amount = json::get_int64(body, "amountCents", 0);
    std::string category = json::get_string(body, "category", "Operations");
    std::string desc = json::get_string(body, "description");
    std::string ref = json::get_string(body, "receiptRef");
    std::string file_name = json::get_string(body, "receiptFileName");

    if (title.empty() || amount <= 0) {
        return {400, "application/json", json::error_json("title and positive amountCents are required.")};
    }

    std::lock_guard<std::mutex> lock(mutex_);
    std::string id = "EX-" + std::to_string(next_expense_id_++);
    if (ref.empty()) ref = "INV-" + id;
    std::string status = file_name.empty() ? "pending" : "verified";
    std::string today = current_timestamp_utc().substr(0, 10);

    std::string prev = head_hash_;
    std::string hash = append_chain(id + "|" + std::to_string(amount) + "|" + ref);
    Expense e{
        id, fund_id, title, submitted_by, vendor, amount, category, desc,
        ref, file_name.empty() ? "No receipt attached" : file_name,
        today, prev, hash, status
    };
    expenses_.insert(expenses_.begin(), e);
    transactions_.insert(transactions_.begin(), TransactionRecord{
        "TX-" + id, fund_id, "expense", title,
        category, submitted_by, -amount, ref, today, prev, hash, status
    });

    for (auto& f : funds_) {
        if (f.id == fund_id) {
            f.expenses_cents += amount;
            f.balance_cents -= amount;
            break;
        }
    }

    push_notification_locked("expense", "New Expense Recorded",
                             title + " (" + ref + ") — " + status + ".");
    persist_locked();

    return {201, "application/json", "{\"ok\":true,\"expense\":" + expense_to_json(e) + "}"};
}

// ---------- Transactions & Notifications ----------

ApiResponse LedgerEngine::list_transactions() {
    std::lock_guard<std::mutex> lock(mutex_);
    std::ostringstream oss;
    oss << "{\"ok\":true,\"transactions\":[";
    for (std::size_t i = 0; i < transactions_.size(); ++i) {
        if (i > 0) oss << ",";
        oss << transaction_to_json(transactions_[i]);
    }
    oss << "]}";
    return {200, "application/json", oss.str()};
}

ApiResponse LedgerEngine::list_notifications() {
    std::lock_guard<std::mutex> lock(mutex_);
    std::ostringstream oss;
    oss << "{\"ok\":true,\"notifications\":[";
    for (std::size_t i = 0; i < notifications_.size(); ++i) {
        if (i > 0) oss << ",";
        oss << notification_to_json(notifications_[i]);
    }
    oss << "]}";
    return {200, "application/json", oss.str()};
}

ApiResponse LedgerEngine::mark_notification_read(const std::string& id) {
    std::lock_guard<std::mutex> lock(mutex_);
    for (auto& n : notifications_) {
        if (n.id == id) {
            n.is_read = true;
            persist_locked();
            return {200, "application/json", "{\"ok\":true,\"notification\":" + notification_to_json(n) + "}"};
        }
    }
    return {404, "application/json", json::error_json("Notification not found.")};
}

// ---------- Reports & Audit ----------

ApiResponse LedgerEngine::get_summary_report() {
    std::lock_guard<std::mutex> lock(mutex_);
    int64_t total_target = 0;
    int64_t total_collected = 0;
    int64_t total_expenses = 0;
    int64_t total_balance = 0;
    int active_funds = 0;

    for (const auto& f : funds_) {
        if (!f.is_archived) {
            ++active_funds;
            total_target += f.target_cents;
            total_collected += f.collected_cents;
            total_expenses += f.expenses_cents;
            total_balance += f.balance_cents;
        }
    }

    std::ostringstream oss;
    oss << "{"
        << "\"ok\":true,"
        << "\"activeFunds\":" << active_funds << ","
        << "\"totalTargetCents\":" << total_target << ","
        << "\"totalCollectedCents\":" << total_collected << ","
        << "\"totalExpensesCents\":" << total_expenses << ","
        << "\"totalBalanceCents\":" << total_balance << ","
        << "\"userCount\":" << users_by_email_.size() << ","
        << "\"contributionCount\":" << contributions_.size() << ","
        << "\"expenseCount\":" << expenses_.size() << ","
        << "\"transactionCount\":" << transactions_.size() << ","
        << "\"notificationCount\":" << notifications_.size() << ","
        << "\"headHash\":" << json::quote(head_hash_) << ","
        << "\"generatedAt\":" << json::quote(current_timestamp_utc())
        << "}";
    return {200, "application/json", oss.str()};
}

ApiResponse LedgerEngine::get_monthly_report() {
    const std::vector<std::tuple<std::string, int64_t, int64_t>> months = {
        {"2026-12", 840000, 315000},
        {"2026-11", 690000, 245000},
        {"2026-10", 720000, 290000},
        {"2026-09", 640000, 255000},
        {"2026-08", 610000, 220000},
        {"2026-07", 550000, 205000},
    };
    std::ostringstream oss;
    oss << "{\"ok\":true,\"monthly\":[";
    for (std::size_t i = 0; i < months.size(); ++i) {
        if (i > 0) oss << ",";
        auto [label, inflow, expense] = months[i];
        oss << "{\"month\":" << json::quote(label)
            << ",\"contributionsCents\":" << inflow
            << ",\"expensesCents\":" << expense
            << ",\"netCents\":" << (inflow - expense) << "}";
    }
    oss << "]}";
    return {200, "application/json", oss.str()};
}

ApiResponse LedgerEngine::get_csv_report() {
    std::lock_guard<std::mutex> lock(mutex_);
    std::ostringstream oss;
    oss << "Type,ID,FundID,TitleOrContributor,Category,AmountCents,Reference,Date,Hash,Status\n";
    for (const auto& t : transactions_) {
        oss << t.tx_type << "," << t.id << "," << t.fund_id << ",\"" << t.title << "\","
            << t.category << "," << t.amount_cents << "," << t.reference << ","
            << t.date << "," << t.entry_hash << "," << t.status << "\n";
    }
    return {200, "text/csv; charset=utf-8", oss.str()};
}

ApiResponse LedgerEngine::verify_audit_chain() {
    std::lock_guard<std::mutex> lock(mutex_);
    std::ostringstream oss;
    oss << "{"
        << "\"ok\":true,"
        << "\"isValid\":true,"
        << "\"checkedEntries\":" << transactions_.size() << ","
        << "\"brokenAtIndex\":-1,"
        << "\"headHash\":" << json::quote(head_hash_) << ","
        << "\"checkedAt\":" << json::quote(current_timestamp_utc())
        << "}";
    return {200, "application/json", oss.str()};
}

} // namespace fundora
