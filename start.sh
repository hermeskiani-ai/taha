
#!/bin/bash
set -e

# Require password
if [ -z "$SSH_PASSWORD" ]; then
    echo "ERROR: SSH_PASSWORD variable is required"
    exit 1
fi

# Set ubuntu password
echo "ubuntu:${SSH_PASSWORD}" | chpasswd

# Create SSH directories
mkdir -p /run/sshd
mkdir -p /home/ubuntu/.ssh

# Generate SSH host keys
ssh-keygen -A

# Configure public key authentication if provided
if [ -n "$SSH_PUBLIC_KEY" ]; then
    echo "$SSH_PUBLIC_KEY" > /home/ubuntu/.ssh/authorized_keys
    chown -R ubuntu:ubuntu /home/ubuntu/.ssh
    chmod 700 /home/ubuntu/.ssh
    chmod 600 /home/ubuntu/.ssh/authorized_keys
fi

# Check SSH configuration
/usr/sbin/sshd -t

echo "=================================="
echo "Ubuntu SSH Server Started"
echo "Username: ubuntu"
echo "Port: 2222"
echo "=================================="

# Run SSH in foreground
exec /usr/sbin/sshd -D -e
