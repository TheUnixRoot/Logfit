cmake_minimum_required(VERSION 3.10)
project(LogFit_Project LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# --- Configuration & Paths ---
# Note: These paths are environment-dependent. 
# In a real CI/Docker environment, these should be set via environment variables or CMake toolchain files.
set(TBBROOT $ENV{TBBROOT})
set(CLROOT $ENV{CLROOT})
set(SYCL_INCLUDE $ENV{SYCL_INCLUDE})

# Fallbacks for local development if env vars are missing
if(NOT TBBROOT)
    message(WARNING "TBBROOT not set. Build might fail.")
endif()

# --- Subdirectories ---

# 1. Build the core library
add_subdirectory(lib)

# 2. Build the executables/examples
add_subdirectory(oneTBB2020)
