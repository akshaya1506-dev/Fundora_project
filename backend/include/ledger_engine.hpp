#pragma once

#include "database.hpp"
#include "models.hpp"

#include <mutex>
#include <string>
#include <unordered_map>
#include <vector>

namespace fundora {

struct ApiResponse {
    int status_code = 200;
    std::string content_type = "application/json";
    std::string body;
};

/// Thread-safe core engine powering Fundora's C++ REST API with persistent
/// disk storage for Users, Funds, Contributions, Expenses, Transactions, and
/// Notifications tables.
class LedgerEngine {
public:
    explicit LedgerEngine(std::string data_dir = "data");

    // Auth endpoints (Users table)
    ApiResponse register_user(const std::string& body);
    ApiResponse login_user(const std::string& body);
    ApiResponse logout_user(const std::string& token);
    ApiResponse get_current_user(const std::string& token);

    // Funds endpoints (Funds table)
    ApiResponse list_funds();
    ApiResponse get_fund(const std::string& fund_id);
    ApiResponse create_fund(const std::string& body);
    ApiResponse update_fund(const std::string& fund_id, const std::string& body);
    ApiResponse archive_fund(const std::string& fund_id, bool archived);

    // Contributions endpoints (Contributions table)
    ApiResponse list_contributions();
    ApiResponse create_contribution(const std::string& body);

    // Expenses endpoints (Expenses table)
    ApiResponse list_expenses();
    ApiResponse create_expense(const std::string& body);

    // Transactions & Notifications endpoints
    ApiResponse list_transactions();
    ApiResponse list_notifications();
    ApiResponse mark_notification_read(const std::string& id);

    // Reports & Audit endpoints
    ApiResponse get_summary_report();
    ApiResponse get_monthly_report();
    ApiResponse get_csv_report();
    ApiResponse verify_audit_chain();

private:
    std::mutex mutex_;
    PersistentDatabase db_;
    std::unordered_map<std::string, User> users_by_email_;
    std::unordered_map<std::string, Session> sessions_by_token_;
    std::vector<Fund> funds_;
    std::vector<Contribution> contributions_;
    std::vector<Expense> expenses_;
    std::vector<TransactionRecord> transactions_;
    std::vector<NotificationRecord> notifications_;
    std::string head_hash_ = "000000000000";
    int next_fund_id_ = 4;
    int next_contrib_id_ = 1052;
    int next_expense_id_ = 8840;
    int next_notification_id_ = 10;

    void seed_initial_data();
    void persist_locked();
    void push_notification_locked(const std::string& category,
                                  const std::string& title,
                                  const std::string& message);
    std::string append_chain(const std::string& payload);
    static std::string to_lower(std::string s);
    static std::string fund_to_json(const Fund& f);
    static std::string contribution_to_json(const Contribution& c);
    static std::string expense_to_json(const Expense& e);
    static std::string transaction_to_json(const TransactionRecord& t);
    static std::string notification_to_json(const NotificationRecord& n);
    static std::string session_to_json(const Session& s);
};

} // namespace fundora
