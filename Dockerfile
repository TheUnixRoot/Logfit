# Use Intel oneAPI base toolkit as a base for SYCL/DPC++ support
FROM intel/oneapi-basekit:latest

# Set working directory
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    cmake \
    build-essential \
    git \
    && rm -rf /var/lib/apt/lists/*

# Copy the project files
COPY . .

# Create build directory
RUN mkdir build

# Build the project
# We use -DCMAKE_BUILD_TYPE=Release to ensure optimized binaries
RUN cmake -B build -DCMAKE_BUILD_TYPE=Release && \
    cmake --build build -j$(nproc)

# Default command: Run the 'Devices' executable to verify hardware visibility
# This serves as a smoke test.
CMD ["./build/oneTBB2020/Devices"]
