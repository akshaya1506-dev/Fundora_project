#include "database.hpp"

#include <cstdio>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <sstream>

namespace fundora {

namespace fs = std::filesystem;

PersistentDatabase::PersistentDatabase(std::string data_dir)
    : data_dir_(std::move(data_dir)) {
    std::error_code ec;
    fs::create_directories(data_dir_, ec);
}

std::string PersistentDatabase::escape_field(const std::string& s) {
    std::string out;
    out.reserve(s.size());
    for (char c : s) {
        switch (c) {
            case '\\': out += "\\\\"; break;
            case '\t': out += "\\t";  break;
            case '\n': out += "\\n";  break;
            case '\r': out += "\\r";  break;
            default:   out.push_back(c); break;
        }
    }
    return out;
}

std::string PersistentDatabase::unescape_field(const std::string& s) {
    std::string out;
    out.reserve(s.size());
    for (std::size_t i = 0; i < s.size(); ++i) {
        if (s[i] == '\\' && i + 1 < s.size()) {
            char next = s[++i];
            switch (next) {
                case '\\': out.push_back('\\'); break;
                case 't':  out.push_back('\t'); break;
                case 'n':  out.push_back('\n'); break;
                case 'r':  out.push_back('\r'); break;
                default:   out.push_back(next); break;
            }
        } else {
            out.push_back(s[i]);
        }
    }
    return out;
}

std::vector<std::string> PersistentDatabase::split_line(const std::string& line) {
    std::vector<std::string> cols;
    std::string current;
    for (char c : line) {
        if (c == '\t') {
            cols.push_back(unescape_field(current));
            current.clear();
        } else {
            current.push_back(c);
        }
    }
    cols.push_back(unescape_field(current));
    return cols;
}

bool PersistentDatabase::write_atomic(const std::string& path,
                                      const std::string& content) const {
    const std::string tmp_path = path + ".tmp";
    {
        std::ofstream ofs(tmp_path, std::ios::binary | std::ios::trunc);
        if (!ofs.is_open()) return false;
        ofs.write(content.data(), static_cast<std::streamsize>(content.size()));
        ofs.flush();
        if (!ofs.good()) return false;
    }
    std::error_code ec;
    fs::rename(tmp_path, path, ec);
    if (ec) {
        fs::remove(path, ec);
        ec.clear();
        fs::rename(tmp_path, path, ec);
    }
    return !ec;
}

bool PersistentDatabase::load(
    std::unordered_map<std::string, User>& users,
    std::vector<Fund>& funds,
    std::vector<Contribution>& contributions,
    std::vector<Expense>& expenses,
    std::vector<TransactionRecord>& transactions,
    std::vector<NotificationRecord>& notifications,
    std::string& head_hash
) {
    const std::string db_path = (fs::path(data_dir_) / "funds.tbl").string();
    if (!fs::exists(db_path)) {
        return false; // Signal caller to seed initial records.
    }

    // Users table
    {
        std::ifstream ifs((fs::path(data_dir_) / "users.tbl").string());
        std::string line;
        while (std::getline(ifs, line)) {
            if (line.empty()) continue;
            auto cols = split_line(line);
            if (cols.size() >= 8) {
                User u{cols[0], cols[1], cols[2], cols[3], cols[4], cols[5], cols[6], cols[7]};
                users[u.email] = std::move(u);
            }
        }
    }

    // Funds table
    {
        std::ifstream ifs((fs::path(data_dir_) / "funds.tbl").string());
        std::string line;
        while (std::getline(ifs, line)) {
            if (line.empty()) continue;
            auto cols = split_line(line);
            if (cols.size() >= 11) {
                funds.push_back(Fund{
                    cols[0], cols[1], cols[2], cols[3],
                    std::strtoll(cols[4].c_str(), nullptr, 10),
                    std::strtoll(cols[5].c_str(), nullptr, 10),
                    std::strtoll(cols[6].c_str(), nullptr, 10),
                    std::strtoll(cols[7].c_str(), nullptr, 10),
                    std::atoi(cols[8].c_str()),
                    cols[9] == "1",
                    cols[10]
                });
            }
        }
    }

    // Contributions table
    {
        std::ifstream ifs((fs::path(data_dir_) / "contributions.tbl").string());
        std::string line;
        while (std::getline(ifs, line)) {
            if (line.empty()) continue;
            auto cols = split_line(line);
            if (cols.size() >= 13) {
                contributions.push_back(Contribution{
                    cols[0], cols[1], cols[2], cols[3],
                    std::strtoll(cols[4].c_str(), nullptr, 10),
                    cols[5], cols[6], cols[7], cols[8], cols[9],
                    cols[10], cols[11], cols[12]
                });
            }
        }
    }

    // Expenses table
    {
        std::ifstream ifs((fs::path(data_dir_) / "expenses.tbl").string());
        std::string line;
        while (std::getline(ifs, line)) {
            if (line.empty()) continue;
            auto cols = split_line(line);
            if (cols.size() >= 14) {
                expenses.push_back(Expense{
                    cols[0], cols[1], cols[2], cols[3], cols[4],
                    std::strtoll(cols[5].c_str(), nullptr, 10),
                    cols[6], cols[7], cols[8], cols[9], cols[10],
                    cols[11], cols[12], cols[13]
                });
            }
        }
    }

    // Transactions table
    {
        std::ifstream ifs((fs::path(data_dir_) / "transactions.tbl").string());
        std::string line;
        while (std::getline(ifs, line)) {
            if (line.empty()) continue;
            auto cols = split_line(line);
            if (cols.size() >= 12) {
                transactions.push_back(TransactionRecord{
                    cols[0], cols[1], cols[2], cols[3], cols[4], cols[5],
                    std::strtoll(cols[6].c_str(), nullptr, 10),
                    cols[7], cols[8], cols[9], cols[10], cols[11]
                });
            }
        }
    }

    // Notifications table
    {
        std::ifstream ifs((fs::path(data_dir_) / "notifications.tbl").string());
        std::string line;
        while (std::getline(ifs, line)) {
            if (line.empty()) continue;
            auto cols = split_line(line);
            if (cols.size() >= 6) {
                notifications.push_back(NotificationRecord{
                    cols[0], cols[1], cols[2], cols[3], cols[4] == "1", cols[5]
                });
            }
        }
    }

    // Chain head metadata
    {
        std::ifstream ifs((fs::path(data_dir_) / "meta.tbl").string());
        std::string stored_head;
        if (std::getline(ifs, stored_head) && !stored_head.empty()) {
            head_hash = stored_head;
        }
    }

    return !funds.empty();
}

bool PersistentDatabase::save(
    const std::unordered_map<std::string, User>& users,
    const std::vector<Fund>& funds,
    const std::vector<Contribution>& contributions,
    const std::vector<Expense>& expenses,
    const std::vector<TransactionRecord>& transactions,
    const std::vector<NotificationRecord>& notifications,
    const std::string& head_hash
) const {
    bool ok = true;

    // users.tbl
    {
        std::ostringstream oss;
        for (const auto& [_, u] : users) {
            oss << escape_field(u.id) << '\t'
                << escape_field(u.full_name) << '\t'
                << escape_field(u.email) << '\t'
                << escape_field(u.community_name) << '\t'
                << escape_field(u.role) << '\t'
                << escape_field(u.password_salt) << '\t'
                << escape_field(u.password_hash) << '\t'
                << escape_field(u.created_at) << '\n';
        }
        ok = write_atomic((fs::path(data_dir_) / "users.tbl").string(), oss.str()) && ok;
    }

    // funds.tbl
    {
        std::ostringstream oss;
        for (const auto& f : funds) {
            oss << escape_field(f.id) << '\t'
                << escape_field(f.name) << '\t'
                << escape_field(f.description) << '\t'
                << escape_field(f.category) << '\t'
                << f.target_cents << '\t'
                << f.collected_cents << '\t'
                << f.expenses_cents << '\t'
                << f.balance_cents << '\t'
                << f.member_count << '\t'
                << (f.is_archived ? "1" : "0") << '\t'
                << escape_field(f.created_at) << '\n';
        }
        ok = write_atomic((fs::path(data_dir_) / "funds.tbl").string(), oss.str()) && ok;
    }

    // contributions.tbl
    {
        std::ostringstream oss;
        for (const auto& c : contributions) {
            oss << escape_field(c.id) << '\t'
                << escape_field(c.fund_id) << '\t'
                << escape_field(c.contributor_name) << '\t'
                << escape_field(c.contributor_email) << '\t'
                << c.amount_cents << '\t'
                << escape_field(c.category) << '\t'
                << escape_field(c.payment_method) << '\t'
                << escape_field(c.payment_reference) << '\t'
                << escape_field(c.note) << '\t'
                << escape_field(c.date) << '\t'
                << escape_field(c.prev_hash) << '\t'
                << escape_field(c.entry_hash) << '\t'
                << escape_field(c.status) << '\n';
        }
        ok = write_atomic((fs::path(data_dir_) / "contributions.tbl").string(), oss.str()) && ok;
    }

    // expenses.tbl
    {
        std::ostringstream oss;
        for (const auto& e : expenses) {
            oss << escape_field(e.id) << '\t'
                << escape_field(e.fund_id) << '\t'
                << escape_field(e.title) << '\t'
                << escape_field(e.submitted_by) << '\t'
                << escape_field(e.vendor_name) << '\t'
                << e.amount_cents << '\t'
                << escape_field(e.category) << '\t'
                << escape_field(e.description) << '\t'
                << escape_field(e.receipt_ref) << '\t'
                << escape_field(e.receipt_file_name) << '\t'
                << escape_field(e.date) << '\t'
                << escape_field(e.prev_hash) << '\t'
                << escape_field(e.entry_hash) << '\t'
                << escape_field(e.status) << '\n';
        }
        ok = write_atomic((fs::path(data_dir_) / "expenses.tbl").string(), oss.str()) && ok;
    }

    // transactions.tbl
    {
        std::ostringstream oss;
        for (const auto& t : transactions) {
            oss << escape_field(t.id) << '\t'
                << escape_field(t.fund_id) << '\t'
                << escape_field(t.tx_type) << '\t'
                << escape_field(t.title) << '\t'
                << escape_field(t.category) << '\t'
                << escape_field(t.actor_name) << '\t'
                << t.amount_cents << '\t'
                << escape_field(t.reference) << '\t'
                << escape_field(t.date) << '\t'
                << escape_field(t.prev_hash) << '\t'
                << escape_field(t.entry_hash) << '\t'
                << escape_field(t.status) << '\n';
        }
        ok = write_atomic((fs::path(data_dir_) / "transactions.tbl").string(), oss.str()) && ok;
    }

    // notifications.tbl
    {
        std::ostringstream oss;
        for (const auto& n : notifications) {
            oss << escape_field(n.id) << '\t'
                << escape_field(n.category) << '\t'
                << escape_field(n.title) << '\t'
                << escape_field(n.message) << '\t'
                << (n.is_read ? "1" : "0") << '\t'
                << escape_field(n.created_at) << '\n';
        }
        ok = write_atomic((fs::path(data_dir_) / "notifications.tbl").string(), oss.str()) && ok;
    }

    ok = write_atomic((fs::path(data_dir_) / "meta.tbl").string(), head_hash + "\n") && ok;
    return ok;
}

} // namespace fundora
