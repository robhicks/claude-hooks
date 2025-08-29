#!/bin/bash
# Visual feedback for hook triggers

# Source colors
source /Users/bryansparks/.claude/subagent-colors.sh

# Get hook type and context
HOOK_TYPE="${1:-Unknown}"
HOOK_CONTEXT="${2:-No context}"
TIMESTAMP=$(date "+%H:%M:%S")

# Function to display hook trigger
show_hook_trigger() {
    local hook_type="$1"
    local context="$2"
    
    # Choose color based on hook type
    case "$hook_type" in
        "PreEdit"|"PreToolUse")
            COLOR=$COLOR_OPTIMIZE
            ICON="⚡"
            ;;
        "PostEdit"|"PostToolUse")
            COLOR=$COLOR_QA
            ICON="✓"
            ;;
        "UserPromptSubmit")
            COLOR=$COLOR_CTO
            ICON="🚀"
            ;;
        "Expert")
            COLOR=$COLOR_BACKEND
            ICON="👤"
            ;;
        "Security")
            COLOR=$COLOR_SECURITY
            ICON="🔒"
            ;;
        "Testing")
            COLOR=$COLOR_QA_TESTING
            ICON="🧪"
            ;;
        *)
            COLOR=$COLOR_WORKFLOW
            ICON="🔧"
            ;;
    esac
    
    # Display hook trigger notification
    echo -e "${COLOR}[$TIMESTAMP] $ICON HOOK: $hook_type | $context${COLOR_RESET}"
}

# Log to file for debugging
LOG_FILE="/tmp/claude-hooks.log"
echo "[$TIMESTAMP] Hook triggered: $HOOK_TYPE - $HOOK_CONTEXT" >> "$LOG_FILE"

# Show visual feedback
show_hook_trigger "$HOOK_TYPE" "$HOOK_CONTEXT"

# Add voice notification
/Users/bryansparks/.claude/audio/voice-notifications.sh hook "$HOOK_TYPE" "$HOOK_CONTEXT" &

# Optional: Show hook chain if multiple hooks
if [ -n "$3" ]; then
    echo -e "${COLOR_WORKFLOW}  └─ Chain: $3${COLOR_RESET}"
fi