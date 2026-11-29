
FROM --platform=linux/amd64 ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    openssh-server \
    sudo \
    curl wget git \
    nano vim htop \
    net-tools iputils-ping \
    ca-certificates \
    python3 python3-pip python3-venv \
    nodejs npm \
    unzip zip procps \
    && rm -rf /var/lib/apt/lists/*

# Create and configure SSH user
RUN if ! id ubuntu >/dev/null 2>&1; then \
      useradd -m -s /bin/bash ubuntu; \
    fi \
    && usermod -s /bin/bash -aG sudo ubuntu \
    && echo 'ubuntu ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/ubuntu \
    && chmod 0440 /etc/sudoers.d/ubuntu

# Configure SSH server
RUN mkdir -p /run/sshd /etc/ssh/sshd_config.d \
    && sed -i 's/^Include /#Include /' /etc/ssh/sshd_config \
    && printf '%s\n' \
      'Port 2222' \
      'AddressFamily inet' \
      'ListenAddress 0.0.0.0' \
      'PasswordAuthentication yes' \
      'KbdInteractiveAuthentication no' \
      'UsePAM yes' \
      'PermitRootLogin no' \
      'PubkeyAuthentication yes' \
      'AllowUsers ubuntu' \
      'LogLevel DEBUG3' \
      > /etc/ssh/sshd_config.d/railway.conf

EXPOSE 2222

# Start SSH server
CMD ["/bin/bash", "-lc", "set -e; echo 'ubuntu:Test123456!' | chpasswd; mkdir -p /run/sshd; ssh-keygen -A; /usr/sbin/sshd -t; echo 'SSH SERVER STARTED'; exec /usr/sbin/sshd -D -e"]
