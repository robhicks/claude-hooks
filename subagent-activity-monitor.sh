#!/bin/bash
# Visual monitoring system for subagent activity

# Source color configuration
source /Users/bryansparks/.claude/subagent-colors.sh

# Function to display subagent activity
show_subagent_activity() {
    local agent="$1"
    local status="$2"
    local message="$3"
    
    case "$agent" in
        "cto-architect")
            icon="🏗️"
            color="$COLOR_CTO"
            ;;
        "qa-testing")
            icon="🧪"
            color="$COLOR_QA"
            ;;
        "documentation")
            icon="📚"
            color="$COLOR_DOCS"
            ;;
        "frontend-dev")
            icon="🎨"
            color="$COLOR_FRONTEND"
            ;;
        "security")
            icon="🔒"
            color="$COLOR_SECURITY"
            ;;
        "optimization")
            icon="⚡"
            color="$COLOR_OPTIMIZE"
            ;;
        "workflow-orchestrator")
            icon="🎯"
            color="$COLOR_WORKFLOW"
            ;;
        "devops")
            icon="🚀"
            color="$COLOR_DEVOPS"
            ;;
        "ux-ui-reviewer")
            icon="💎"
            color="$COLOR_UX_UI"
            ;;
        "bug-triage")
            icon="🐛"
            color="$COLOR_BUG"
            ;;
        "backend-engineer")
            icon="🔧"
            color="$COLOR_BACKEND"
            ;;
        "general-purpose")
            icon="🤖"
            color="$COLOR_BOLD"
            ;;
        *)
            icon="📋"
            color="$COLOR_RESET"
            ;;
    esac
    
    # Display status with appropriate formatting
    local agent_upper=$(echo "$agent" | tr '[:lower:]' '[:upper:]')
    
    case "$status" in
        "starting")
            echo -e "${color}${COLOR_BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${COLOR_RESET}"
            echo -e "${color}${icon} [${agent_upper}] STARTING${COLOR_RESET}"
            echo -e "${color}Task: ${message}${COLOR_RESET}"
            echo -e "${color}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${COLOR_RESET}"
            ;;
        "working")
            echo -e "${color}${icon} [${agent_upper}]: ${message}${COLOR_RESET}"
            ;;
        "analyzing")
            echo -e "${color}${icon} [${agent_upper}] 🔍 Analyzing: ${message}${COLOR_RESET}"
            ;;
        "complete")
            echo -e "${color}${icon} [${agent_upper}] ✅ Complete${COLOR_RESET}"
            if [ -n "$message" ]; then
                echo -e "${color}Result: ${message}${COLOR_RESET}"
            fi
            echo -e "${color}────────────────────────────────────────${COLOR_RESET}"
            ;;
        "error")
            echo -e "${COLOR_SECURITY}${icon} [${agent_upper}] ❌ Error: ${message}${COLOR_RESET}"
            ;;
        *)
            echo -e "${color}${icon} [${agent_upper}]: ${message}${COLOR_RESET}"
            ;;
    esac
}

# Function to simulate subagent progress
show_progress() {
    local agent="$1"
    local steps=("$@")
    
    # Remove first argument (agent name)
    steps=("${steps[@]:1}")
    
    for step in "${steps[@]}"; do
        show_subagent_activity "$agent" "working" "$step"
        sleep 0.5
    done
}

# Export functions
export -f show_subagent_activity
export -f show_progress

# If called directly with arguments, show activity
if [ $# -gt 0 ]; then
    show_subagent_activity "$@"
fi