#!/usr/bin/env bash
# ==============================================================================
# Helper script to launch the Docker environment for:
# - Practical Assessment 1: Botnet Classifier (PySpark Logistic Regression)
# - Practical Assessment 2: K-Means Clustering (Serial & PySpark RDD)
# ==============================================================================

set -e

CONTAINER_NAME="spark_ml_assignments"
PORT="8888"

# Get repository root directory (where this script lives)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Check if Docker is running
if ! docker info >/dev/null 2>&1; then
    echo "Error: Docker does not seem to be running."
    echo "Please launch Docker Desktop and try again."
    exit 1
fi

# Automatic CPU architecture detection (Apple Silicon ARM64 vs Intel/AMD x86_64)
ARCH="$(uname -m)"
if [ "$ARCH" = "arm64" ]; then
    DOCKERFILE="${SCRIPT_DIR}/docker/Dockerfile_mac"
    IMAGE_NAME="spark-ml-assignments-arm64"
    echo "Detected Apple Silicon architecture (arm64): using Dockerfile_mac"
else
    DOCKERFILE="${SCRIPT_DIR}/docker/Dockerfile"
    IMAGE_NAME="spark-ml-assignments-x86"
    echo "Detected standard architecture (${ARCH}): using Dockerfile"
fi

# Build Docker image if it does not exist yet
if ! docker image inspect "${IMAGE_NAME}" >/dev/null 2>&1; then
    echo "Docker image '${IMAGE_NAME}' not found. Building it now (only needed once)..."
    docker build -t "${IMAGE_NAME}" -f "${DOCKERFILE}" "${SCRIPT_DIR}/docker"
    echo "Image built successfully!"
fi

# Manage container state
if docker ps --format '{{.Names}}' | grep -Eq "^${CONTAINER_NAME}\$"; then
    echo "Container '${CONTAINER_NAME}' is already running."
elif docker ps -a --format '{{.Names}}' | grep -Eq "^${CONTAINER_NAME}\$"; then
    echo "Restarting existing container '${CONTAINER_NAME}'..."
    docker start "${CONTAINER_NAME}" >/dev/null
else
    echo "Creating and starting container '${CONTAINER_NAME}' on port ${PORT}..."
    docker run -d \
        --name "${CONTAINER_NAME}" \
        -p "${PORT}:8888" \
        -v "${SCRIPT_DIR}:/opt/work" \
        "${IMAGE_NAME}" >/dev/null
fi

echo "Waiting for Jupyter Notebook to start..."
sleep 3

# Wait for Jupyter Server to be ready
for i in {1..10}; do
    if docker logs "${CONTAINER_NAME}" 2>&1 | grep -q "is running at:"; then
        break
    fi
    sleep 1
done

DISPLAY_URL="http://127.0.0.1:${PORT}/?token=spark"

echo ""
echo "=========================================================================="
echo "Jupyter environment is ready for both assignments!"
echo "Open this URL in your web browser:"
echo "${DISPLAY_URL}"
echo "=========================================================================="
echo ""
echo "Useful commands:"
echo " - Stop the container:          docker stop ${CONTAINER_NAME}"
echo " - Restart the container:       ./start_docker.sh"
echo " - Open a bash shell:           docker exec -it ${CONTAINER_NAME} /bin/bash"
echo " - Remove/reset the container:  docker rm -f ${CONTAINER_NAME}"
echo ""
