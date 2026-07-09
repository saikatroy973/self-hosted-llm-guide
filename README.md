# Self-Hosted LLM Guide: Host GLM 5.2 on Your Own Hardware

A comprehensive guide to hosting open-weight large language models (LLMs) on your own hardware using llama.cpp, with full privacy and control.

## Overview

This project provides step-by-step instructions for self-hosting GLM 5.2, a 1-trillion parameter open-weight LLM, on your own server. Learn about quantization, hardware requirements, and how to run your own AI inference server.

## Key Concepts

### What is an LLM?
A Large Language Model consists of two main components:
- **Inference Code**: The server that handles requests and responses
- **Weights**: The trained parameters (floating-point numbers) that contain the model's intelligence

### What are Weights?
- A weight is a single floating-point number
- GLM 5.2 has ~1 trillion weights
- At 16-bit precision, this requires ~2TB storage
- Weights can be quantized to reduce size

### Quantization
Quantization reduces the precision of weights to save storage and memory:

| Quantization | Bits | Storage (1T params) | Quality |
|--------------|------|---------------------|---------|
| BF16 (Original) | 16 | ~2TB | Best |
| 8-bit | 8 | ~1TB | Good |
| 4-bit | 4 | ~500GB | Acceptable |
| 2-bit | 2 | ~250GB | Reduced |
| 1-bit | 1 | ~125GB | Minimal |

**Trade-off**: Lower quantization = less storage/memory but reduced accuracy.

## Hardware Requirements

### Minimum Requirements
- **RAM**: 16GB+ (more is better for larger context windows)
- **Storage**: 50GB+ for quantized models
- **CPU**: Multi-core processor

### Recommended for GLM 5.2
- **RAM**: 64GB+ for 4-bit quantization
- **Storage**: 100GB+ SSD
- **CPU**: 16+ cores

### Cloud Options
- **Bluehost VPS**: Virtual Dedicated Server with up to 64 vCPU and 384GB RAM
- **AWS**: c5/r5 instances with high memory
- **GCP**: n2-highmem instances

## Quick Start

### 1. Install llama.cpp

```bash
# Clone the repository
git clone https://github.com/ggml-org/llama.cpp.git
cd llama.cpp

# Build from source (Linux/Mac)
cmake -B build
cmake --build build --config Release

# Or download pre-built binary from releases
# https://github.com/ggml-org/llama.cpp/releases
```

### 2. Download GLM 5.2 Weights

```bash
# Install Hugging Face CLI
pip install huggingface-hub

# Create models directory
mkdir -p models/glm-5.2

# Download quantized weights (smaller variant)
huggingface-cli download unsloth/glm-5.2-gguf \
  --include "UD-IQ1_S/*" \
  --local-dir models/glm-5.2
```

### 3. Start the Server

```bash
./build/bin/llama-server \
  -m models/glm-5.2/UD-IQ1_S/GLM-5.2-UD-IQ1_S-00001-of-00006.gguf \
  -c 8000 \
  --chat-template gemma \
  --host 127.0.0.1 \
  --port 1337
```

### 4. Test the API

```bash
curl http://127.0.0.1:1337/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "GLM-5.2",
    "messages": [{"role": "user", "content": "Count from 1 to 5"}],
    "stream": true
  }'
```

## Configuration Options

### Server Flags
| Flag | Description | Default |
|------|-------------|---------|
| `-m` | Model path | Required |
| `-c` | Context window size | 2048 |
| `--chat-template` | Template engine | auto |
| `--host` | Bind address | 127.0.0.1 |
| `--port` | Server port | 8080 |

### Context Window
- Larger context = more RAM usage
- Start with 8000 tokens for testing
- Can scale to 1M tokens on large machines

## Integration Examples

### OpenCode Configuration
```json
{
  "provider": {
    "name": "glm-5.2-self-hosted",
    "type": "openai",
    "baseURL": "http://127.0.0.1:1337/v1"
  }
}
```

### Python Client
```python
from openai import OpenAI

client = OpenAI(
    base_url="http://127.0.0.1:1337/v1",
    api_key="not-needed"
)

response = client.chat.completions.create(
    model="GLM-5.2",
    messages=[{"role": "user", "content": "Hello!"}]
)
print(response.choices[0].message.content)
```

### cURL Example
```bash
curl -s http://127.0.0.1:1337/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "GLM-5.2",
    "messages": [{"role": "user", "content": "Write a simple JS program"}]
  }' | jq '.choices[0].message.content'
```

## Cost Analysis

### API Pricing (OpenRouter)
- **Input**: $1 per million tokens
- **Output**: $3 per million tokens

### Self-Hosting Breakdown
For ~1 billion tokens/month:
- **API Cost**: ~$2,000-4,000/month
- **VPS Cost**: $200-500/month (depending on specs)

**Break-even**: High-volume usage justifies self-hosting.

## Performance Tips

1. **Use GPU**: CUDA acceleration significantly improves speed
2. **Optimize Context**: Only allocate what you need
3. **Warm-up**: First inference is slower; subsequent calls are faster
4. **Monitoring**: Track token/second for performance

## Resources

- [llama.cpp Repository](https://github.com/ggml-org/llama.cpp)
- [GLM 5.2 on Hugging Face](https://huggingface.co/zhipuai/glm-5.2)
- [Unsloth GGUF Quantizations](https://huggingface.co/unsloth/glm-5.2-gguf)

## License

This guide is for educational purposes. Model weights are subject to their respective licenses.

## Contributing

Contributions welcome! Feel free to open issues or submit PRs with improvements.
