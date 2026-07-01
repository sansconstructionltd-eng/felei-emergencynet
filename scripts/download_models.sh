#!/usr/bin/env bash

# ==============================================================================
# Felei EmergencyNet - Episode 6 Local AI Model Packager
# Run on: Internet-connected computer (Linux/macOS/Windows-WSL)
# Purpose: Pre-pulls and packages Ollama models for offline delivery to the Pi.
# ==============================================================================

# Exit immediately if any command returns a non-zero status
set -euo pipefail

MODEL="qwen2.5:1.5b"
ARCHIVE_NAME="ollama_models.tar.gz"

echo "=========================================================="
echo "      Felei EmergencyNet - AI Model Preloader             "
echo "=========================================================="
echo "[*] Preparing to download model: ${MODEL}"

# 1. Check if Docker is installed
if ! command -v docker &>/dev/null; then
    echo "[-] ERROR: Docker is required to run the preloader container." >&2
    exit 1
fi

# 2. Spin up a temporary local Ollama container to download model files
echo -e "\n[*] Spinning up temporary Ollama docker container..."
docker run -d --name temp_ollama_downloader -v temp_ollama_volume:/root/.ollama ollama/ollama:latest

# Wait for container startup
sleep 3

# 3. Pull the target model files inside container
echo -e "\n[*] Pulling model ${MODEL} from Ollama registry..."
docker exec -it temp_ollama_downloader ollama pull "$MODEL"

# 4. Stop downloader container
echo -e "\n[*] Pulling complete. Stopping downloader container..."
docker stop temp_ollama_downloader
docker rm temp_ollama_downloader

# 5. Spin up lightweight alpine container to package the volume files
echo -e "\n[*] Packaging model files into ${ARCHIVE_NAME}..."
docker run --rm -v temp_ollama_volume:/source_dir -v "$(pwd)":/target_dir alpine \
    tar -czf "/target_dir/${ARCHIVE_NAME}" -C /source_dir .

# 6. Clean up temporary volume
echo -e "\n[*] Cleaning up temporary Docker volumes..."
docker volume rm temp_ollama_volume

echo "=========================================================="
echo "  Success! Packed model archive created: ${ARCHIVE_NAME}"
echo "=========================================================="
echo "  How to install on the offline Raspberry Pi:"
echo "  1. Copy ${ARCHIVE_NAME} to the Pi via USB Flash Drive."
echo "  2. Extract the archive directly into the Ollama Docker volume folder:"
echo "     sudo tar -xzf ${ARCHIVE_NAME} -C /var/lib/docker/volumes/felei_docker_ollama_data/_data/"
echo "  3. Restart the services: 'docker-compose restart ollama'"
echo "=========================================================="
