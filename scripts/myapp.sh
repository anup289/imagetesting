#!/bin/bash
# myapp.sh - Sample application script

APP_NAME="myapp"
VERSION="1.0"
LOG_FILE="/var/log/myapp/myapp.log"

echo "[$APP_NAME v$VERSION] Starting..."
echo "$(date): Application started" >> "$LOG_FILE" 2>/dev/null || true
echo "[$APP_NAME] Hello from RPM package!"
echo "[$APP_NAME] Running successfully."
