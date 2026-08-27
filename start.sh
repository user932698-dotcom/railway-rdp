#!/bin/bash

set -e

USERNAME="${RDP_USER:-railway}"
PASSWORD="${RDP_PASSWORD:-}"

if [ -z "$PASSWORD" ]; then
    echo "ERROR: RDP_PASSWORD is not set."
    exit 1
fi

# Create user
if ! id "$USERNAME" >/dev/null 2>&1; then
    useradd -m -s /bin/bash "$USERNAME"
    usermod -aG sudo "$USERNAME"
fi

# Set password
echo "$USERNAME:$PASSWORD" | chpasswd

# Start XFCE when connecting through RDP
cat > "/home/$USERNAME/.xsession" <<EOF
#!/bin/sh
startxfce4
EOF

chmod +x "/home/$USERNAME/.xsession"
chown "$USERNAME:$USERNAME" "/home/$USERNAME/.xsession"

# Prepare XRDP
mkdir -p /run/xrdp
rm -f /run/xrdp/xrdp.pid
rm -f /run/xrdp/xrdp-sesman.pid

echo "================================"
echo " Railway RDP Server"
echo " User: $USERNAME"
echo " Port: 3389"
echo "================================"

exec /usr/bin/supervisord -n -c /etc/supervisor/conf.d/supervisord.conf
