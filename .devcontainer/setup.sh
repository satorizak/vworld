#!/bin/bash
export DEBIAN_FRONTEND=noninteractive
apt-get update -q && apt-get install -y -q sudo

# Install Apache, PHP, curl, CA certs, and git
sudo DEBIAN_FRONTEND=noninteractive TZ=Etc/UTC apt-get update -q
sudo DEBIAN_FRONTEND=noninteractive TZ=Etc/UTC apt-get install -y -q --no-install-recommends apache2 php libapache2-mod-php curl ca-certificates git
sudo rm -rf /var/lib/apt/lists/*

# Link folders to web root
sudo ln -sfn /workspaces/vworld/1uworld /var/www/html/1uworld
sudo ln -sfn /workspaces/vworld/1worldthings /var/www/html/1worldthings

# Set permissions
mkdir -p /workspaces/vworld/1uworld/data /workspaces/vworld/1uworld/billboards
sudo chmod -R 777 /workspaces/vworld/1uworld/data
sudo chmod -R 777 /workspaces/vworld/1uworld/billboards

# Start Apache
sudo service apache2 start >/dev/null 2>&1

echo "Setup complete!"
