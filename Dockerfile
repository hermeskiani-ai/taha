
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
    procps \
    && rm -rf /var/lib/apt/lists/*

RUN if ! id ubuntu >/dev/null 2>&1; then \
    useradd -m -s /bin/bash ubuntu; \
    fi && \
    usermod -s /bin/bash -aG sudo ubuntu && \
    mkdir -p /home/ubuntu && \
    chown -R ubuntu:ubuntu /home/ubuntu

RUN echo 'ubuntu ALL=(ALL) NOPASSWD:ALL' \
    > /etc/sudoers.d/ubuntu && \
    chmod 0440 /etc/sudoers.d/ubuntu

RUN mkdir -p /run/sshd /etc/ssh/sshd_config.d && \
    printf '%s\n' \
    'Port 2222' \
    'PasswordAuthentication yes' \
    'PermitRootLogin no' \
    'PubkeyAuthentication yes' \
    'AllowUsers ubuntu' \
    > /etc/ssh/sshd_config.d/railway.conf

EXPOSE 2222

CMD ["/bin/bash", "-c", "set -e; test -n \"$SSH_PASSWORD\" || { echo 'SSH_PASSWORD is missing'; exit 1; }; echo \"ubuntu:$SSH_PASSWORD\" | chpasswd; mkdir -p /run/sshd; ssh-keygen -A; if [ -n \"$SSH_PUBLIC_KEY\" ]; then mkdir -p /home/ubuntu/.ssh; echo \"$SSH_PUBLIC_KEY\" > /home/ubuntu/.ssh/authorized_keys; chown -R ubuntu:ubuntu /home/ubuntu/.ssh; chmod 700 /home/ubuntu/.ssh; chmod 600 /home/ubuntu/.ssh/authorized_keys; fi; /usr/sbin/sshd -t; echo 'Ubuntu SSH Server Started'; exec /usr/sbin/sshd -D -e"]
