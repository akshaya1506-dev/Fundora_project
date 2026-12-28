#pragma once

#include <cstddef>
#include <string>

namespace fundora {

/// Pure C++17 SHA-256 and cryptographic utility helpers.
std::string sha256_hex(const std::string& input);

/// Generates a random hex token using std::random_device.
std::string generate_random_hex(std::size_t num_bytes = 16);

/// Key-stretched salted SHA-256 hash for local credential verification.
std::string hash_password_salted(const std::string& password,
                                 const std::string& salt,
                                 int rounds = 4096);

/// Constant-time string comparison.
bool constant_time_equals(const std::string& a, const std::string& b);

/// Short 12-char SHA-256 ledger chain hash.
std::string compute_entry_hash(const std::string& prev_hash,
                               const std::string& payload);

/// Current UTC timestamp formatted as YYYY-MM-DD HH:MM:SS UTC.
std::string current_timestamp_utc();

} // namespace fundora
