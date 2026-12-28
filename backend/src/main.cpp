#include "json_util.hpp"
#include "ledger_engine.hpp"

#include <cstdlib>
#include <iostream>
#include <sstream>
#include <string>
#include <thread>

#if defined(_WIN32)
#include <winsock2.h>
#include <ws2tcpip.h>
#if defined(_MSC_VER)
#pragma comment(lib, "ws2_32.lib")
#endif
using SocketHandle = SOCKET;
static constexpr SocketHandle kInvalidSocket = INVALID_SOCKET;
static void close_socket(SocketHandle s) { closesocket(s); }
#else
#include <arpa/inet.h>
#include <netinet/in.h>
#include <sys/socket.h>
#include <unistd.h>
using SocketHandle = int;
static constexpr SocketHandle kInvalidSocket = -1;
static void close_socket(SocketHandle s) { close(s); }
#endif

namespace {

struct HttpRequest {
    std::string method;
    std::string path;
    std::string auth_token;
    std::string body;
};

std::string status_text(int code) {
    switch (code) {
        case 200: return "OK";
        case 201: return "Created";
        case 204: return "No Content";
        case 400: return "Bad Request";
        case 401: return "Unauthorized";
        case 404: return "Not Found";
        case 409: return "Conflict";
        default:  return "Internal Server Error";
    }
}

std::string trim(const std::string& s) {
    std::size_t start = 0;
    while (start < s.size() && (s[start] == ' ' || s[start] == '\t' || s[start] == '\r' || s[start] == '\n')) {
        ++start;
    }
    std::size_t end = s.size();
    while (end > start && (s[end - 1] == ' ' || s[end - 1] == '\t' || s[end - 1] == '\r' || s[end - 1] == '\n')) {
        --end;
    }
    return s.substr(start, end - start);
}

HttpRequest parse_request(const std::string& raw) {
    HttpRequest req;
    std::size_t header_end = raw.find("\r\n\r\n");
    std::string header_block = header_end == std::string::npos ? raw : raw.substr(0, header_end);
    req.body = header_end == std::string::npos ? "" : raw.substr(header_end + 4);

    std::istringstream iss(header_block);
    std::string request_line;
    if (std::getline(iss, request_line)) {
        std::istringstream line_ss(request_line);
        std::string full_path;
        line_ss >> req.method >> full_path;
        auto qpos = full_path.find('?');
        req.path = qpos == std::string::npos ? full_path : full_path.substr(0, qpos);
    }

    std::string header_line;
    while (std::getline(iss, header_line)) {
        if (header_line.rfind("Authorization:", 0) == 0 || header_line.rfind("authorization:", 0) == 0) {
            std::string val = trim(header_line.substr(14));
            if (val.rfind("Bearer ", 0) == 0) {
                req.auth_token = trim(val.substr(7));
            } else {
                req.auth_token = val;
            }
        }
    }
    return req;
}

fundora::ApiResponse route_request(fundora::LedgerEngine& engine, const HttpRequest& req) {
    if (req.method == "OPTIONS") {
        return {204, "text/plain", ""};
    }

    // Health
    if (req.method == "GET" && req.path == "/api/v1/health") {
        return {200, "application/json", "{\"ok\":true,\"service\":\"fundora-cpp-backend\",\"version\":\"1.0.0\"}"};
    }

    // Authentication
    if (req.method == "POST" && req.path == "/api/v1/auth/register") {
        return engine.register_user(req.body);
    }
    if (req.method == "POST" && req.path == "/api/v1/auth/login") {
        return engine.login_user(req.body);
    }
    if (req.method == "POST" && req.path == "/api/v1/auth/logout") {
        return engine.logout_user(req.auth_token);
    }
    if (req.method == "GET" && req.path == "/api/v1/auth/me") {
        return engine.get_current_user(req.auth_token);
    }

    // Funds
    if (req.method == "GET" && req.path == "/api/v1/funds") {
        return engine.list_funds();
    }
    if (req.method == "POST" && req.path == "/api/v1/funds") {
        return engine.create_fund(req.body);
    }
    const std::string funds_prefix = "/api/v1/funds/";
    if (req.path.rfind(funds_prefix, 0) == 0) {
        std::string rest = req.path.substr(funds_prefix.size());
        auto slash = rest.find('/');
        if (slash == std::string::npos) {
            if (req.method == "GET") return engine.get_fund(rest);
            if (req.method == "PUT" || req.method == "PATCH") return engine.update_fund(rest, req.body);
        } else {
            std::string fund_id = rest.substr(0, slash);
            std::string action = rest.substr(slash + 1);
            if (req.method == "POST" && action == "archive") {
                return engine.archive_fund(fund_id, true);
            }
            if (req.method == "POST" && action == "restore") {
                return engine.archive_fund(fund_id, false);
            }
        }
    }

    // Contributions
    if (req.method == "GET" && req.path == "/api/v1/contributions") {
        return engine.list_contributions();
    }
    if (req.method == "POST" && req.path == "/api/v1/contributions") {
        return engine.create_contribution(req.body);
    }

    // Expenses
    if (req.method == "GET" && req.path == "/api/v1/expenses") {
        return engine.list_expenses();
    }
    if (req.method == "POST" && req.path == "/api/v1/expenses") {
        return engine.create_expense(req.body);
    }

    // Transactions & Notifications
    if (req.method == "GET" && req.path == "/api/v1/transactions") {
        return engine.list_transactions();
    }
    if (req.method == "GET" && req.path == "/api/v1/notifications") {
        return engine.list_notifications();
    }
    const std::string notif_prefix = "/api/v1/notifications/";
    if (req.method == "POST" && req.path.rfind(notif_prefix, 0) == 0) {
        std::string rest = req.path.substr(notif_prefix.size());
        auto slash = rest.find('/');
        if (slash != std::string::npos && rest.substr(slash + 1) == "read") {
            return engine.mark_notification_read(rest.substr(0, slash));
        }
    }

    // Reports & Audit
    if (req.method == "GET" && req.path == "/api/v1/reports/summary") {
        return engine.get_summary_report();
    }
    if (req.method == "GET" && req.path == "/api/v1/reports/monthly") {
        return engine.get_monthly_report();
    }
    if (req.method == "GET" && req.path == "/api/v1/reports/csv") {
        return engine.get_csv_report();
    }
    if (req.method == "GET" && req.path == "/api/v1/audit/verify") {
        return engine.verify_audit_chain();
    }

    return {404, "application/json", fundora::json::error_json("Endpoint not found: " + req.path)};
}

std::string format_http_response(const fundora::ApiResponse& res) {
    std::ostringstream oss;
    oss << "HTTP/1.1 " << res.status_code << " " << status_text(res.status_code) << "\r\n"
        << "Content-Type: " << res.content_type << "\r\n"
        << "Content-Length: " << res.body.size() << "\r\n"
        << "Access-Control-Allow-Origin: *\r\n"
        << "Access-Control-Allow-Methods: GET, POST, PUT, PATCH, OPTIONS\r\n"
        << "Access-Control-Allow-Headers: Content-Type, Authorization\r\n"
        << "Connection: close\r\n\r\n"
        << res.body;
    return oss.str();
}

void handle_client(SocketHandle client, fundora::LedgerEngine& engine) {
    std::string raw;
    char buffer[4096];
    std::size_t expected_length = 0;
    std::size_t header_end = std::string::npos;

    while (true) {
        int bytes = recv(client, buffer, sizeof(buffer), 0);
        if (bytes <= 0) break;
        raw.append(buffer, static_cast<std::size_t>(bytes));

        if (header_end == std::string::npos) {
            header_end = raw.find("\r\n\r\n");
            if (header_end != std::string::npos) {
                std::string headers = raw.substr(0, header_end);
                auto cl_pos = headers.find("Content-Length:");
                if (cl_pos == std::string::npos) cl_pos = headers.find("content-length:");
                if (cl_pos != std::string::npos) {
                    expected_length = static_cast<std::size_t>(
                        std::strtoul(headers.c_str() + cl_pos + 15, nullptr, 10));
                }
            }
        }
        if (header_end != std::string::npos && raw.size() >= header_end + 4 + expected_length) {
            break;
        }
        if (raw.size() > 1024 * 1024) break; // 1 MB guard
    }

    if (!raw.empty()) {
        HttpRequest req = parse_request(raw);
        fundora::ApiResponse res = route_request(engine, req);
        std::string payload = format_http_response(res);
        send(client, payload.c_str(), static_cast<int>(payload.size()), 0);
    }
    close_socket(client);
}

} // namespace

int main(int argc, char* argv[]) {
    int port = 8080;
    if (argc > 1) {
        int parsed = std::atoi(argv[1]);
        if (parsed > 0 && parsed < 65536) port = parsed;
    }

#if defined(_WIN32)
    WSADATA wsa_data{};
    if (WSAStartup(MAKEWORD(2, 2), &wsa_data) != 0) {
        std::cerr << "WSAStartup failed.\n";
        return 1;
    }
#endif

    SocketHandle server = socket(AF_INET, SOCK_STREAM, 0);
    if (server == kInvalidSocket) {
        std::cerr << "Failed to create socket.\n";
        return 1;
    }

    int opt = 1;
#if defined(_WIN32)
    setsockopt(server, SOL_SOCKET, SO_REUSEADDR, reinterpret_cast<const char*>(&opt), sizeof(opt));
#else
    setsockopt(server, SOL_SOCKET, SO_REUSEADDR, &opt, sizeof(opt));
#endif

    sockaddr_in addr{};
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = htonl(INADDR_ANY);
    addr.sin_port = htons(static_cast<uint16_t>(port));

    if (bind(server, reinterpret_cast<sockaddr*>(&addr), sizeof(addr)) != 0) {
        std::cerr << "Failed to bind port " << port << ".\n";
        close_socket(server);
        return 1;
    }

    if (listen(server, 32) != 0) {
        std::cerr << "Failed to listen on port " << port << ".\n";
        close_socket(server);
        return 1;
    }

    fundora::LedgerEngine engine("c:\\Fundora\\Common-Template\\Source-Code\\backend\\data");
    std::cout << "Fundora C++17 REST API running on http://127.0.0.1:" << port << "\n"
              << "Health check: GET /api/v1/health\n";

    while (true) {
        sockaddr_in client_addr{};
#if defined(_WIN32)
        int client_len = sizeof(client_addr);
#else
        socklen_t client_len = sizeof(client_addr);
#endif
        SocketHandle client = accept(server, reinterpret_cast<sockaddr*>(&client_addr), &client_len);
        if (client == kInvalidSocket) continue;
        std::thread(handle_client, client, std::ref(engine)).detach();
    }

    close_socket(server);
#if defined(_WIN32)
    WSACleanup();
#endif
    return 0;
}
