#!/bin/bash
# Setup script for Self-Hosted LLM Guide
# This script installs llama.cpp and downloads GLM 5.2 weights

set -e

echo "=== Self-Hosted LLM Setup ==="
echo ""

# Check system requirements
echo "Checking system requirements..."
RAM_GB=$(sysctl hw.memsize | awk '{print int($2/1024/1024/1024)}')
STORAGE_GB=$(df -g . | tail -1 | awk '{print $4}')

echo "Available RAM: ${RAM_GB}GB"
echo "Available Storage: ${STORAGE_GB}GB"

if [ "$RAM_GB" -lt 16 ]; then
    echo "Warning: Less than 16GB RAM detected. Performance may be limited."
fi

# Install dependencies
echo ""
echo "Installing dependencies..."

# Check if brew is installed (macOS)
if command -v brew &> /dev/null; then
    echo "Using Homebrew to install dependencies..."
    brew install cmake gcc
# Check if apt is installed (Ubuntu/Debian)
elif command -v apt &> /dev/null; then
    echo "Using apt to install dependencies..."
    sudo apt update
    sudo apt install -y build-essential cmake git python3-pip
else
    echo "Please install cmake and build tools manually."
fi

# Install Python dependencies
echo ""
echo "Installing Python packages..."
pip3 install --break-system-packages huggingface-hub requests

# Clone and build llama.cpp
echo ""
echo "Setting up llama.cpp..."

if [ ! -d "llama.cpp" ]; then
    echo "Cloning llama.cpp repository..."
    git clone https://github.com/ggml-org/llama.cpp.git
fi

cd llama.cpp

echo "Building llama.cpp..."
cmake -B build
cmake --build build --config Release

cd ..

# Create models directory
echo ""
echo "Creating models directory..."
mkdir -p models/glm-5.2

echo ""
echo "=== Setup Complete ==="
echo ""
echo "Next steps:"
echo "1. Download GLM 5.2 weights:"
echo "   huggingface-cli download unsloth/glm-5.2-gguf --include 'UD-IQ1_S/*' --local-dir models/glm-5.2"
echo ""
echo "2. Start the server:"
echo "   cd llama.cpp && ./build/bin/llama-server -m ../models/glm-5.2/UD-IQ1_S/GLM-5.2-UD-IQ1_S-00001-of-00006.gguf -c 8000 --chat-template gemma --host 127.0.0.1 --port 1337"
echo ""
echo "3. Test the API:"
echo "   curl http://127.0.0.1:1337/v1/chat/completions -H 'Content-Type: application/json' -d '{\"model\": \"GLM-5.2\", \"messages\": [{\"role\": \"user\", \"content\": \"Hello!\"}]}'"
