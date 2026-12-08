# Base image for Linux / Windows / Intel x86_64
FROM ubuntu:22.04

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64

# Install system dependencies
RUN apt-get update && apt-get install -y \
    openjdk-11-jdk \
    python3 \
    python3-pip \
    curl && \
    apt-get clean

WORKDIR /opt/work

# Upgrade pip and install Python packages
RUN pip3 install --upgrade pip
COPY requirements.txt /requirements.txt
RUN pip3 install -r /requirements.txt

# Expose Jupyter port
EXPOSE 8888

# Add entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
RUN sed -i 's/\r$//' /entrypoint.sh

# Default command
CMD ["/entrypoint.sh"]
