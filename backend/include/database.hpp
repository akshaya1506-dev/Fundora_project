#pragma once

#include "models.hpp"

#include <string>
#include <unordered_map>
#include <vector>

namespace fundora {

/// Persistent atomic file-backed database storing all 6 Fundora tables:
/// Users, Funds, Contributions, Expenses, Transactions, and Notifications.
class PersistentDatabase {
public:
    explicit PersistentDatabase(std::string data_dir = "data");

    bool load(
        std::unordered_map<std::string, User>& users,
        std::vector<Fund>& funds,
        std::vector<Contribution>& contributions,
        std::vector<Expense>& expenses,
        std::vector<TransactionRecord>& transactions,
        std::vector<NotificationRecord>& notifications,
        std::string& head_hash
    );

    bool save(
        const std::unordered_map<std::string, User>& users,
        const std::vector<Fund>& funds,
        const std::vector<Contribution>& contributions,
        const std::vector<Expense>& expenses,
        const std::vector<TransactionRecord>& transactions,
        const std::vector<NotificationRecord>& notifications,
        const std::string& head_hash
    ) const;

    const std::string& data_dir() const { return data_dir_; }

private:
    std::string data_dir_;

    static std::string escape_field(const std::string& s);
    static std::string unescape_field(const std::string& s);
    static std::vector<std::string> split_line(const std::string& line);
    bool write_atomic(const std::string& path, const std::string& content) const;
};

} // namespace fundora
