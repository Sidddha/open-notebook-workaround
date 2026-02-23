.PHONY: help install-nvidia setup up down logs clean

help:
	@echo "Available commands:"
	@echo "  make install-nvidia  - Install NVIDIA container toolkit"
	@echo "  make setup           - Create necessary directories"
	@echo "  make up              - Start all services"
	@echo "  make down            - Stop all services"
	@echo "  make logs            - View logs"
	@echo "  make clean           - Remove everything (careful!)"
	@echo "  make pull-models     - Pull models into Ollama"

install-nvidia:
	@echo "Installing NVIDIA container toolkit..."
	curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
	curl -fsSL https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list | sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list
	sudo apt-get update
	sudo apt-get install -y nvidia-container-toolkit
	sudo nvidia-ctk runtime configure --runtime=docker
	sudo systemctl restart docker

setup:
	mkdir -p surreal_data notebook_data models
	@echo "✅ Directories created"

up:
	docker compose up -d
	@echo "✅ Services started"
	@echo "📊 Open Notebook: http://localhost:8502"
	@echo "🦙 Ollama API: http://localhost:11434"
	@echo "💾 SurrealDB: http://localhost:8000"

down:
	docker compose down

logs:
	docker compose logs -f

pull-models:
	docker exec ollama ollama pull qwen3
	docker exec ollama ollama pull mxbai-embed-large
	@echo "✅ Models pulled"

clean:
	docker compose down -v
	rm -rf surreal_data opennotebook_data
	@echo "✅ Cleaned up"