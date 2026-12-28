#pragma once

#include <cstdint>
#include <string>
#include <vector>

namespace fundora {

struct User {
    std::string id;
    std::string full_name;
    std::string email;
    std::string community_name;
    std::string role; // "admin" | "member"
    std::string password_salt;
    std::string password_hash;
    std::string created_at;
};

struct Session {
    std::string token;
    std::string user_id;
    std::string full_name;
    std::string email;
    std::string community_name;
    std::string role;
    std::string created_at;
};

struct Fund {
    std::string id;
    std::string name;
    std::string description;
    std::string category;
    int64_t target_cents = 0;
    int64_t collected_cents = 0;
    int64_t expenses_cents = 0;
    int64_t balance_cents = 0;
    int member_count = 1;
    bool is_archived = false;
    std::string created_at;
};

struct Contribution {
    std::string id;
    std::string fund_id;
    std::string contributor_name;
    std::string contributor_email;
    int64_t amount_cents = 0;
    std::string category;
    std::string payment_method;
    std::string payment_reference;
    std::string note;
    std::string date;
    std::string prev_hash;
    std::string entry_hash;
    std::string status; // "verified" | "pending"
};

struct Expense {
    std::string id;
    std::string fund_id;
    std::string title;
    std::string submitted_by;
    std::string vendor_name;
    int64_t amount_cents = 0;
    std::string category;
    std::string description;
    std::string receipt_ref;
    std::string receipt_file_name;
    std::string date;
    std::string prev_hash;
    std::string entry_hash;
    std::string status; // "verified" | "pending"
};

struct AuditResult {
    bool is_valid = true;
    std::size_t checked_entries = 0;
    int broken_at_index = -1;
    std::string head_hash;
    std::string checked_at;
};

struct TransactionRecord {
    std::string id;
    std::string fund_id;
    std::string tx_type; // "contribution" | "expense"
    std::string title;
    std::string category;
    std::string actor_name;
    int64_t amount_cents = 0;
    std::string reference;
    std::string date;
    std::string prev_hash;
    std::string entry_hash;
    std::string status;
};

struct NotificationRecord {
    std::string id;
    std::string category; // "contribution" | "expense" | "fund_update" | "announcement"
    std::string title;
    std::string message;
    bool is_read = false;
    std::string created_at;
};

} // namespace fundora
