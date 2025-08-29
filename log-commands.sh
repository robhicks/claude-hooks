#!/bin/bash
# Hook to log important commands for debugging agent workflows

command="$1"
log_file="$HOME/.claude/command-history.log"

# Create log directory if it doesn't exist
mkdir -p "$(dirname "$log_file")"

# Log timestamp and command
echo "[$(date '+%Y-%m-%d %H:%M:%S')] $command" >> "$log_file"

# Special handling for certain commands
case "$command" in
    *"python"*"test"*)
        echo "🧪 Running Python tests"
        ;;
    *"npm run"*)
        echo "📦 Running npm script"
        ;;
    *"docker"*)
        echo "🐳 Docker command detected"
        ;;
    *"git"*)
        echo "📝 Git operation"
        ;;
esac