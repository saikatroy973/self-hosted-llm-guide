# Quick Start Guide

## Prerequisites

- Linux/Mac OS (Windows via WSL2)
- 16GB+ RAM recommended
- 50GB+ free storage
- Internet connection for downloading weights

## Option 1: Manual Setup

### Step 1: Install llama.cpp

```bash
# Clone repository
git clone https://github.com/ggml-org/llama.cpp.git
cd llama.cpp

# Build
cmake -B build
cmake --build build --config Release
```

### Step 2: Download Weights

```bash
# Install Hugging Face CLI
pip install huggingface-hub

# Download GLM 5.2 quantized weights (~217GB)
huggingface-cli download unsloth/glm-5.2-gguf \
  --include "UD-IQ1_S/*" \
  --local-dir models/glm-5.2
```

### Step 3: Start Server

```bash
./build/bin/llama-server \
  -m models/glm-5.2/UD-IQ1_S/GLM-5.2-UD-IQ1_S-00001-of-00006.gguf \
  -c 8000 \
  --chat-template gemma \
  --host 127.0.0.1 \
  --port 1337
```

### Step 4: Test

```bash
curl http://127.0.0.1:1337/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "GLM-5.2",
    "messages": [{"role": "user", "content": "Hello!"}]
  }'
```

## Option 2: Docker Setup

```bash
# Build and start
docker-compose up -d

# Check logs
docker-compose logs -f

# Stop
docker-compose down
```

## Option 3: Automated Setup

```bash
# Run setup script
chmod +x setup.sh
./setup.sh
```

## Using the Client

```bash
# Interactive chat
python3 client.py

# Or with custom server URL
python3 client.py http://your-server:1337/v1
```

## Configuration

Edit `config.json` to customize:
- Server host/port
- Model path
- Context size
- Quantization level

## Troubleshooting

### Server won't start
- Check if port 1337 is in use
- Verify model files exist in `models/glm-5.2/`
- Ensure sufficient RAM

### Slow performance
- Reduce context size with `-c 4000`
- Use a smaller quantization level
- Consider GPU acceleration

### Connection refused
- Verify server is running: `curl http://127.0.0.1:1337/health`
- Check firewall settings
- Ensure correct host/port binding

## Next Steps

1. Increase context size for longer conversations
2. Set up reverse proxy for remote access
3. Integrate with your applications
4. Monitor performance metrics
