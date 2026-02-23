# 🦙 Local NotebookLM - Open Source AI Notebook with Ollama

A complete, privacy-focused alternative to Google's NotebookLM that runs entirely on your local machine using open-source models and Docker.

## 📋 Overview

This project combines [Open Notebook](https://github.com/lfnovo/open-notebook) with [Ollama](https://ollama.com/) to create a powerful AI-powered research assistant that:
- 🔒 **Keeps all your data local** - No data leaves your machine
- 🎮 **Runs on your own hardware** - Uses GPU acceleration when available
- 🆓 **Completely free** - No API costs, no subscription
- 🧠 **Uses state-of-the-art open-source models** - Llama, Qwen, Mistral, and more

## 🏗️ Architecture

```
┌─────────────────┐     ┌──────────────────┐     ┌─────────────────┐
│   Open Notebook │────▶│     SurrealDB    │     │     Ollama      │
│   (Web UI + API)│     │   (Vector Store) │     │  (Model Server) │
└─────────────────┘     └──────────────────┘     └─────────────────┘
         │                        │                        │
         └────────────────────────┼────────────────────────┘
                          Docker Network
```

## 🚀 Quick Start

### Prerequisites

- Docker and Docker Compose
- NVIDIA GPU (optional, but recommended)
- NVIDIA Container Toolkit (for GPU support)

## 💻 Hardware Requirements & Warnings

### Minimum Requirements

| Component | Minimum | Recommended | Notes |
|-----------|---------|-------------|-------|
| **RAM** | 8GB | 16GB+ | For 3B models + OS |
| **Storage** | 10GB free | 50GB+ | Models are 2-8GB each |
| **CPU** | 4 cores | 8 cores | More cores = faster processing |
| **GPU** | None (CPU only) | NVIDIA 8GB+ VRAM | Optional but highly recommended |

### ⚠️ **IMPORTANT WARNINGS FOR LAPTOPS & WEAK DEVICES**

#### **Laptop Users - Please Read Carefully!**

Running AI models locally is **computationally intensive**. Here's what to expect on different laptops:

| Laptop Type | What You Can Run | Performance | Thermal Impact |
|-------------|------------------|-------------|----------------|
| **Modern Gaming Laptop** (RTX GPU) | 7B-13B models | ⚡⚡⚡ Good | Fans loud, warm |
| **MacBook M1/M2/M3** (8GB+) | 3B-7B models | ⚡⚡ Good | Warm, efficient |
| **MacBook Intel** | 3B models only | ⚡ Okay | Hot, fans loud |
| **Thin & Light Windows** (no GPU) | 1B-3B models | ⚡ Slow | Very hot, throttles |
| **Older Laptop** (5+ years) | Not recommended | ❌ Poor | Risk of overheating |

## 🚀 Quick Start

### Prerequisites

- Docker and Docker Compose plugin
- GNU Make 4.0+
- NVIDIA GPU + Container Toolkit (optional, for GPU acceleration)

### Installation and setup

```bash
# 1. Clone the repository
git clone https://github.com/yourusername/local-notebooklm
cd local-notebooklm

# 2. Copy environment file (edit with your secure password)
cp .env.example .env

# 3. If using NVIDIA GPU, install container toolkit
make install-nvidia

# 4. Create necessary directories
make setup

# 5. Start all services
make up

# 6. Pull recommended models (in another terminal)
make pull-models
```

### Service Management

| Command | Description |
|---------|-------------|
| `make up` | Start all services |
| `make down` | Stop all services |
| `make logs` | View real-time logs |
| `make clean` | ⚠️ Remove everything (containers, volumes, data) |

### Post-Installation

After running `make up`:

1. **Access Open Notebook**: `http://localhost:8502`
2. **Login** with password from your `.env` file
3. **Configure models** in Settings → Models:
   - Add language model (e.g., `qwen3`)
   - Add embedding model (e.g., `mxbai-embed-large`)
   - Set them as defaults

### Quick Verification

```bash
# Check if services are running
make logs

# Test Ollama connection
curl http://localhost:11434/api/tags

# Test Open Notebook can reach Ollama
docker exec open_notebook-1 curl -s http://ollama:11434/api/tags
```

---

6. **Access Open Notebook**
- Open your browser to `http://localhost:8502`
- Login with the password from your `.env` file

## 🧠 Open Models Reference

This project uses two **types** of AI models, each serving a different purpose:

### 1. Language Models (LLMs) - For Chat & Text Generation

These models power the conversational interface, answer questions, and generate summaries based on your documents.

| Model | Size | RAM/VRAM | Speed | Quality | Use Case |
|-------|------|----------|-------|---------|----------|
| **qwen2.5:3b** | 3B | ~4GB | ⚡⚡⚡ | Good | General chat, document Q&A |
| **qwen2.5:7b** | 7B | ~8GB | ⚡⚡ | Better | Complex reasoning, detailed answers |
| **llama3.2:3b** | 3B | ~4GB | ⚡⚡⚡ | Good | Fast responses, Meta's latest |
| **llama3.1:8b** | 8B | ~8GB | ⚡⚡ | Very Good | Balanced performance/quality |
| **mistral:7b** | 7B | ~8GB | ⚡⚡ | Very Good | Strong all-rounder |
| **phi3:3.8b** | 3.8B | ~4GB | ⚡⚡⚡ | Good | Microsoft's efficient model |
| **gemma2:2b** | 2B | ~2GB | ⚡⚡⚡⚡ | Decent | Google's lightweight option |

**Pull command:**
```bash
docker exec ollama ollama pull qwen2.5:3b
```

### 2. Embedding Models - For Document Search & Retrieval

These models convert text into mathematical vectors (embeddings) that enable semantic search. They determine how well the system can find relevant information in your documents.

| Model | Context Length | RAM | Speed | Quality | Use Case |
|-------|---------------|-----|-------|---------|----------|
| **nomic-embed-text** | 8192 tokens | ~1GB | ⚡⚡ | ⭐⭐⭐⭐⭐ | **Best for long documents** - handles large chunks |
| **mxbai-embed-large** | 512 tokens | ~1GB | ⚡⚡⚡ | ⭐⭐⭐⭐ | Good balance, but limited context |
| **all-minilm** | 256 tokens | ~500MB | ⚡⚡⚡⚡ | ⭐⭐⭐ | Fastest, for short texts only |
| **bge-micro-v2** | 512 tokens | ~300MB | ⚡⚡⚡⚡ | ⭐⭐ | Ultra-lightweight, for constrained systems |

**Critical Note on Context Length:**
- **Context length** = maximum tokens a model can process at once
- If your document chunks exceed this length, you'll get `"input length exceeds context length"` errors
- **nomic-embed-text (8192 tokens)** is recommended for most documents
- **mxbai-embed-large (512 tokens)** requires smaller chunk sizes (500 tokens or less)

**Pull command:**
```bash
docker exec ollama ollama pull nomic-embed-text
```

### 3. Recommended Combinations

| Hardware | Language Model | Embedding Model | Notes |
|----------|---------------|-----------------|-------|
| **8GB RAM, no GPU** | `qwen2.5:3b` or `phi3:3.8b` | `all-minilm` | Minimal setup |
| **16GB RAM, no GPU** | `qwen2.5:7b` or `llama3.1:8b` | `nomic-embed-text` | Good performance |
| **8GB VRAM GPU** | `llama3.1:8b` | `nomic-embed-text` | GPU acceleration |
| **24GB+ VRAM GPU** | `llama3.3:70b` (quantized) | `nomic-embed-text` | Maximum quality |

## ⚙️ Configuration

### Environment Variables

Create a `.env` file:
```env
# Required: Change this to a secure string
OPEN_NOTEBOOK_ENCRYPTION_KEY=your_secure_password_here

# Database (defaults)
SURREAL_USER=root
SURREAL_PASSWORD=root

# Optional: Force GPU usage
USE_GPU=true
```

### Docker Compose Configuration

The `docker-compose.yml` includes:
- **SurrealDB**: Vector database for document storage
- **Ollama**: Model server with GPU support
- **Open Notebook**: Main application with Web UI

## 🎯 Usage Guide

### 1. **Configure Models in Open Notebook**
- Go to **Settings** → **Models**
- Click **Add Model** for each model type:
  - **Language Model**: Select Ollama, enter model name (e.g., `qwen2.5:3b`)
  - **Embedding Model**: Select Ollama, enter model name (e.g., `nomic-embed-text`)
- Set defaults:
  - Chat Model: Your chosen language model
  - Transformation Model: Same as chat model
  - Embedding Model: Your chosen embedding model

### 2. **Create a Notebook**
- Click "New Notebook"
- Give it a name

### 3. **Add Sources**
Upload various document types:
- 📄 PDF files
- 📝 Text files
- 🔗 Website URLs
- 🎥 YouTube videos
- 📎 Word documents

### 4. **Ask Questions**
- Type questions about your documents
- The system retrieves relevant chunks
- Language model generates answers based on context

## 🛠️ Maintenance Commands

### Container Management
```bash
# View logs
docker-compose logs -f

# Stop services
docker-compose down

# Restart a specific service
docker-compose restart open_notebook

# Rebuild (after changes)
docker-compose up -d --build
```

### Model Management
```bash
# List available models
docker exec ollama ollama list

# List running models
docker exec ollama ollama ps

# Pull a new model
docker exec ollama ollama pull qwen2.5:7b

# Remove a model
docker exec ollama ollama rm qwen2.5:3b

# Check GPU usage
docker exec ollama nvidia-smi
```

### Data Management
```bash
# Backup data
tar -czf backup-$(date +%Y%m%d).tar.gz surreal_data/ notebook_data/

# Restore data
tar -xzf backup-20250223.tar.gz
```

## 🔍 Troubleshooting

### Common Issues & Solutions

| Issue | Solution |
|-------|----------|
| **"input length exceeds context length"** | Use `nomic-embed-text` (8192 context) or reduce chunk size |
| **Ollama not using GPU** | Check `nvidia-smi`, verify `deploy.resources` in compose |
| **Can't connect to Ollama** | Ensure `OLLAMA_BASE_URL=http://ollama:11434` in compose |
| **Slow responses** | Try smaller models (3B instead of 7B) or check GPU usage |

### Diagnostic Commands
```bash
# Check if Ollama sees GPU
docker exec ollama nvidia-smi

# Test embedding generation
curl -X POST http://localhost:11434/api/embeddings \
  -d '{"model": "nomic-embed-text", "prompt": "test"}'

# Check Open Notebook logs
docker-compose logs open_notebook | tail -50
```

## 📊 Performance Tuning

### For CPU-only systems
- Use smaller models: `qwen2.5:3b`, `phi3:3.8b`
- Use lightweight embedding: `all-minilm`
- Reduce parallel requests: `OLLAMA_NUM_PARALLEL=1`

### For GPU systems
- Use larger models: `qwen2.5:7b`, `llama3.1:8b`
- Use high-quality embedding: `nomic-embed-text`
- Increase batch size: `OLLAMA_NUM_PARALLEL=2`

## 🔐 Security Notes

- Change `OPEN_NOTEBOOK_ENCRYPTION_KEY` to a strong password
- All data stays local - no API calls to external services
- Database credentials are stored in environment variables
- Consider using Traefik or Nginx for HTTPS in production

## 📚 Resources

- [Open Notebook GitHub](https://github.com/lfnovo/open-notebook)
- [Ollama Models Library](https://ollama.com/library)
- [Docker Documentation](https://docs.docker.com/)
- [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html)

## 📄 License

MIT License - feel free to use, modify, and distribute.

---

**Built with** ❤️ using open-source technology