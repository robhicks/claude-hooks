#!/bin/bash
# Voice notifications for agent activities

# Don't source, just call the script
VOICE_SCRIPT="/Users/bryansparks/.claude/audio/voice-notifications.sh"

# Get parameters
AGENT_NAME="${1:-unknown}"
ACTION="${2:-activated}"
DETAILS="${3:-}"

# Log agent activity
echo "[$(date '+%H:%M:%S')] Agent: $AGENT_NAME | Action: $ACTION | Details: $DETAILS" >> /tmp/claude-agents.log

# Handle different agent actions
case "$ACTION" in
    "activated"|"started")
        $VOICE_SCRIPT agent "$AGENT_NAME" "task"
        ;;
    "completed")
        $VOICE_SCRIPT complete "$AGENT_NAME" "success" "$DETAILS"
        ;;
    "failed")
        $VOICE_SCRIPT complete "$AGENT_NAME" "error" "$DETAILS"
        ;;
    "coordinating")
        $VOICE_SCRIPT coordinate "$AGENT_NAME" "$DETAILS"
        ;;
    *)
        # Generic announcement
        $VOICE_SCRIPT agent "$AGENT_NAME" "$ACTION"
        ;;
esac