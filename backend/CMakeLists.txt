cmake_minimum_required(VERSION 3.16)
project(fundora_backend LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(fundora_server
    src/main.cpp
    src/hash_chain.cpp
    src/database.cpp
    src/ledger_engine.cpp
)

target_include_directories(fundora_server PRIVATE include)

if(WIN32)
    target_link_libraries(fundora_server PRIVATE ws2_32)
    target_compile_definitions(fundora_server PRIVATE _CRT_SECURE_NO_WARNINGS WIN32_LEAN_AND_MEAN)
else()
    find_package(Threads REQUIRED)
    target_link_libraries(fundora_server PRIVATE Threads::Threads)
endif()
