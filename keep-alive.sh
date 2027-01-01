#!/bin/bash
while true; do
  # Keep codespace alive (overwrite log so it never eats disk space)
  echo "$(date) - keeping alive" > /tmp/keepalive.log
  # Check if PHP server is running, restart if not
  if ! pgrep -f "php -S 0.0.0.0:80" > /dev/null; then
    echo "$(date) - restarting php server" >> /tmp/keepalive.log
    php -S 0.0.0.0:80 -t /workspaces/vworld > /tmp/php-server.log 2>&1 &
  fi
  sleep 20
done
