
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV PORT=2222

RUN apt-get update && apt-get install -y \
    openssh-server \
    sudo \
    curl \
    wget \
    git \
    nano \
    vim \
    htop \
    net-tools \
    iputils-ping \
    ca-certificates \
    python3 \
    python3-pip \
    python3-venv \
    nodejs \
    npm \
    unzip \
    zip \
    procps \
    && rm -rf /var/lib/apt/lists/*

# Create or configure ubuntu user
RUN if ! id ubuntu >/dev/null 2>&1; then \
        useradd -m -s /bin/bash ubuntu; \
    fi && \
    usermod -s /bin/bash -aG sudo ubuntu && \
    mkdir -p /home/ubuntu && \
    chown -R ubuntu:ubuntu /home/ubuntu

# Configure sudo
RUN echo 'ubuntu ALL=(ALL) NOPASSWD:ALL' \
    > /etc/sudoers.d/ubuntu && \
    chmod 0440 /etc/sudoers.d/ubuntu

# Configure SSH
RUN mkdir -p /var/run/sshd /etc/ssh/sshd_config.d

RUN printf '%s\n' \
    'Port 2222' \
    'AddressFamily any' \
    'PasswordAuthentication yes' \
    'PermitRootLogin no' \
    'PubkeyAuthentication yes' \
    'AllowUsers ubuntu' \
    'UsePAM yes' \
    > /etc/ssh/sshd_config.d/railway.conf

COPY start.sh /start.sh

RUN chmod +x /start.sh

EXPOSE 2222

CMD ["/start.sh"]
