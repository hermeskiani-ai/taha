
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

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
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /var/run/sshd

RUN useradd -m -s /bin/bash ubuntu \
    && usermod -aG sudo ubuntu

RUN echo 'ubuntu ALL=(ALL) NOPASSWD:ALL' \
    > /etc/sudoers.d/ubuntu \
    && chmod 0440 /etc/sudoers.d/ubuntu

RUN mkdir -p /etc/ssh/sshd_config.d \
    && printf '%s\n' \
    'Port 2222' \
    'PasswordAuthentication yes' \
    'PermitRootLogin no' \
    'PubkeyAuthentication yes' \
    'AllowUsers ubuntu' \
    > /etc/ssh/sshd_config.d/railway.conf

COPY start.sh /start.sh

RUN chmod +x /start.sh

EXPOSE 2222

CMD ["/start.sh"]
