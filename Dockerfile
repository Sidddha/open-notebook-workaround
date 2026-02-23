# Use official Python image
FROM python:3.11-slim-bookworm

# Install system dependencies including NVIDIA tools
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    wget \
    git \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Install NVIDIA container toolkit (if needed inside container)
# Usually not needed as GPU access is handled by host

# Set working directory
WORKDIR /app

# Copy requirements first for better caching
# COPY requirements.txt .
# RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY . .

# Create necessary directories
RUN mkdir -p /app/data /app/models /app/logs

# Create startup script
RUN echo '#!/bin/bash\n\
set -e\n\
\n\
echo "🚀 Starting Open Notebook..."\n\
\n\
# Wait for SurrealDB\n\
echo "Waiting for SurrealDB..."\n\
until curl -s http://surrealdb:8000/health > /dev/null; do\n\
    sleep 2\n\
done\n\
echo "✅ SurrealDB is ready!"\n\
\n\
# Wait for Ollama\n\
echo "Waiting for Ollama..."\n\
until curl -s http://ollama:11434/api/tags > /dev/null; do\n\
    sleep 2\n\
done\n\
echo "✅ Ollama is ready!"\n\
\n\
# Pull default models in background\n\
echo "Pulling default models in background..."\n\
curl -X POST http://ollama:11434/api/pull -d "{\\"name\\": \\"qwen2.5:3b\\"}" &\n\
curl -X POST http://ollama:11434/api/pull -d "{\\"name\\": \\"mxbai-embed-large\\"}" &\n\
\n\
# Start the application\n\
echo "Starting Open Notebook server..."\n\
exec uvicorn open_notebook.api:app --host 0.0.0.0 --port 5055 &\n\
\n\
# Start Streamlit UI\n\
exec streamlit run streamlit_app.py --server.port=8502 --server.address=0.0.0.0\n\
' > /app/start.sh && chmod +x /app/start.sh

# Expose ports
EXPOSE 8502 5055

# Set entrypoint
CMD ["/app/start.sh"]