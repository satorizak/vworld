#!/bin/bash
git config --global --add safe.directory /workspaces/vworld
git config core.fileMode false
git config user.name "satorizak"
git config user.email "45840043+satorizak@https://github.com"
git config --global credential.helper '!f() { echo "username=satorizak"; echo "password=${GITHUB_TOKEN}"; }; f'

# Remove Git LFS hooks so git push works without git-lfs installed
rm -f /workspaces/vworld/.git/hooks/pre-push /workspaces/vworld/.git/hooks/post-commit

# Set permissions
mkdir -p /workspaces/vworld/1uworld/data /workspaces/vworld/1uworld/billboards
chmod -R 777 /workspaces/vworld/1uworld/data /workspaces/vworld/1uworld/billboards

# Start PHP built-in web server on port 80
php -S 0.0.0.0:80 -t /workspaces/vworld > /tmp/php-server.log 2>&1 &

# Download cloudflared if missing
if [ ! -f "./cloudflared" ]; then
  echo "Downloading cloudflared..."
  curl -L https://github.com -o cloudflared
  chmod +x cloudflared
fi

# Start keep-alive in background
nohup bash keep-alive.sh > /tmp/keep-alive.log 2>&1 &
echo "Starting Cloudflare tunnel..."

while true; do
    ./cloudflared tunnel --url http://localhost:80 2>&1 | while IFS= read -r line; do
        echo "$line"
        if echo "$line" | grep -q "trycloudflare.com"; then
            URL=$(echo "$line" | grep -o 'https://[^ ]*trycloudflare.com')
            if [ ! -z "$URL" ]; then
                echo "{\"url\":\"$URL\"}" > /workspaces/vworld/world-url.json
                git -C /workspaces/vworld add world-url.json
                git -C /workspaces/vworld commit -m "update tunnel url"
                git -C /workspaces/vworld push --no-verify
                echo "URL published to GitHub: $URL"
            fi
        fi
    done
    echo "Tunnel died, restarting in 5 seconds..."
    sleep 5
done
