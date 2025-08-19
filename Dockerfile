FROM ubuntu:22.04

# Avoid prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Set environment variables
ENV DB_HOST=localhost \
    DB_PORT=3306 \
    REDIS_CACHE=redis://localhost:13000 \
    REDIS_QUEUE=redis://localhost:11000 \
    REDIS_SOCKETIO=redis://localhost:13000 \
    FRAPPE_BENCH_ROOT=/home/frappe/frappe-bench

# Update and install base packages
RUN apt-get update && apt-get install -y \
    sudo \
    curl \
    wget \
    git \
    supervisor \
    software-properties-common

# Install Python 3.10 and pip
RUN apt-get update && apt-get install -y \
    python3.10 \
    python3.10-dev \
    python3.10-venv \
    python3-pip \
    python3-setuptools \
    python3-wheel

# Install Node.js 18.x
RUN curl -fsSL https://deb.nodesource.com/setup_18.x | bash - && \
    apt-get install -y nodejs

# Install MariaDB
RUN apt-get install -y mariadb-server mariadb-client

# Install Redis
RUN apt-get install -y redis-server

# Install other dependencies
RUN apt-get install -y \
    nginx \
    gettext \
    build-essential \
    libssl-dev \
    libffi-dev \
    libmysqlclient-dev \
    xvfb \
    libfontconfig \
    wkhtmltopdf \
    jq \
    vim \
    nano \
    htop \
    gnupg

# Install GitHub CLI
RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | gpg --dearmor -o /usr/share/keyrings/githubcli-archive-keyring.gpg && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | tee /etc/apt/sources.list.d/github-cli.list > /dev/null && \
    apt-get update && \
    apt-get install -y gh

# Create frappe user
RUN useradd -m -s /bin/bash frappe && \
    usermod -aG sudo frappe && \
    echo "frappe ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Install bench CLI
RUN pip3 install frappe-bench

# Create necessary directories
RUN mkdir -p /home/frappe/frappe-bench \
    /var/lib/redis/cache \
    /var/lib/redis/queue \
    /etc/redis/cache \
    /etc/redis/queue

# Configure Redis instances
RUN echo "port 13000" > /etc/redis/cache/redis.conf && \
    echo "daemonize no" >> /etc/redis/cache/redis.conf && \
    echo "dir /var/lib/redis/cache" >> /etc/redis/cache/redis.conf && \
    echo "port 11000" > /etc/redis/queue/redis.conf && \
    echo "daemonize no" >> /etc/redis/queue/redis.conf && \
    echo "dir /var/lib/redis/queue" >> /etc/redis/queue/redis.conf

# Set ownership
RUN chown -R frappe:frappe /home/frappe

# Expose ports
EXPOSE 8000 9000 8001 3306 13000 11000

# Set working directory
WORKDIR /home/frappe

# Switch to frappe user
USER frappe

# Default command
CMD ["/bin/bash"]