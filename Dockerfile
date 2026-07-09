# Dockerfile for Self-Hosted LLM Guide
# Builds a container with llama.cpp and GLM 5.2 support

FROM ubuntu:22.04 AS builder

# Install build dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    wget \
    && rm -rf /var/lib/apt/lists/*

# Clone and build llama.cpp
WORKDIR /app
RUN git clone https://github.com/ggml-org/llama.cpp.git
RUN cd llama.cpp && \
    cmake -B build && \
    cmake --build build --config Release

# Runtime stage
FROM ubuntu:22.04

# Install runtime dependencies
RUN apt-get update && apt-get install -y \
    curl \
    python3 \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

# Install Python packages
RUN pip3 install --break-system-packages huggingface-hub openai

# Copy llama.cpp binary
COPY --from=builder /app/llama.cpp/build/bin/ /usr/local/bin/

# Create models directory
RUN mkdir -p /models/glm-5.2

# Set working directory
WORKDIR /app

# Copy client script
COPY client.py .

# Expose port
EXPOSE 1337

# Default command (will be overridden in docker-compose)
CMD ["llama-server", "--help"]
