
#!/bin/bash
set -e

if [ -z "$SSH_PASSWORD" ]; then
    echo "ERROR: SSH_PASSWORD variable is required"
    exit 1
fi

echo "ubuntu:$SSH_PASSWORD" | chpasswd

mkdir -p /run/sshd
ssh-keygen -A

if [ -n "$SSH_PUBLIC_KEY" ]; then
    mkdir -p /home/ubuntu/.ssh
    echo "$SSH_PUBLIC_KEY" > /home/ubuntu/.ssh/authorized_keys
    chown -R ubuntu:ubuntu /home/ubuntu/.ssh
    chmod 700 /home/ubuntu/.ssh
    chmod 600 /home/ubuntu/.ssh/authorized_keys
fi

echo "Ubuntu SSH Server is starting..."

exec /usr/sbin/sshd -D -e
