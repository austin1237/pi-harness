#!/bin/bash
set -e

PUID=${PUID:-1000}
PGID=${PGID:-1000}

# If already running as the target user (or root is requested), just exec.
if [ "$(id -u)" = "$PUID" ] || [ "$PUID" = "0" ]; then
    exec "$@"
fi

# Ensure the target group exists.
if ! getent group "$PGID" >/dev/null 2>&1; then
    groupadd -g "$PGID" agent
fi

# Ensure the target user exists.
if ! getent passwd "$PUID" >/dev/null 2>&1; then
    useradd -M -u "$PUID" -g "$PGID" -d /home/agent -s /bin/bash agent
fi

USER_NAME=$(getent passwd "$PUID" | cut -d: -f1)

# Make sure home and workspace are owned by the target user so the agent
# can write files, install npm packages locally, etc.
mkdir -p /home/agent
chown -R "$PUID:$PGID" /home/agent /workspace

# Drop privileges and run the original command.
exec gosu "$USER_NAME" "$@"
