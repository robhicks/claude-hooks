#!/bin/bash
# agent-trigger-detector.sh
# Analyzes prompts to suggest agent engagement based on keywords and complexity

# Source color configuration if available
if [ -f "/Users/bryansparks/.claude/subagent-colors.sh" ]; then
    source /Users/bryansparks/.claude/subagent-colors.sh
else
    # Fallback colors
    COLOR_WORKFLOW="\033[0;35m"  # Purple
    COLOR_SECURITY="\033[0;31m"  # Red
    COLOR_OPTIMIZE="\033[0;33m"  # Yellow
    COLOR_RESET="\033[0m"
    COLOR_BOLD="\033[1m"
fi

analyze_prompt() {
    local prompt="$1"
    local prompt_lower=$(echo "$prompt" | tr '[:upper:]' '[:lower:]')
    
    # Count domains involved
    local domain_count=0
    local domains=""
    
    [[ "$prompt_lower" == *"frontend"* ]] || [[ "$prompt_lower" == *"ui"* ]] && {
        ((domain_count++))
        domains="$domains frontend"
    }
    
    [[ "$prompt_lower" == *"backend"* ]] || [[ "$prompt_lower" == *"api"* ]] || [[ "$prompt_lower" == *"server"* ]] && {
        ((domain_count++))
        domains="$domains backend"
    }
    
    [[ "$prompt_lower" == *"test"* ]] || [[ "$prompt_lower" == *"qa"* ]] && {
        ((domain_count++))
        domains="$domains testing"
    }
    
    [[ "$prompt_lower" == *"security"* ]] || [[ "$prompt_lower" == *"auth"* ]] && {
        ((domain_count++))
        domains="$domains security"
    }
    
    [[ "$prompt_lower" == *"deploy"* ]] || [[ "$prompt_lower" == *"infrastructure"* ]] && {
        ((domain_count++))
        domains="$domains devops"
    }
    
    [[ "$prompt_lower" == *"database"* ]] || [[ "$prompt_lower" == *"data"* ]] && {
        ((domain_count++))
        domains="$domains data"
    }
    
    [[ "$prompt_lower" == *"performance"* ]] || [[ "$prompt_lower" == *"optimiz"* ]] && {
        ((domain_count++))
        domains="$domains optimization"
    }
    
    # Check for complexity indicators
    local is_complex=false
    
    if [[ "$prompt_lower" == *"comprehensive"* ]] || \
       [[ "$prompt_lower" == *"analyze"* && "$prompt_lower" == *"test"* ]] || \
       [[ "$prompt_lower" == *"full"* && "$prompt_lower" == *"review"* ]] || \
       [[ "$prompt_lower" == *"implement"* && "$prompt_lower" == *"feature"* ]] || \
       [[ "$prompt_lower" == *"refactor"* ]] || \
       [[ "$prompt_lower" == *"architect"* ]] || \
       [ $domain_count -ge 2 ]; then
        is_complex=true
    fi
    
    # Multi-domain task detection
    if [ $domain_count -ge 2 ] || [ "$is_complex" = true ]; then
        echo -e "${COLOR_WORKFLOW}${COLOR_BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${COLOR_RESET}"
        echo -e "${COLOR_WORKFLOW}🎯 WORKFLOW ORCHESTRATOR RECOMMENDED${COLOR_RESET}"
        echo -e "${COLOR_WORKFLOW}Detected: Multi-domain task requiring coordination${COLOR_RESET}"
        echo -e "${COLOR_WORKFLOW}Domains involved:${domains}${COLOR_RESET}"
        echo -e "${COLOR_WORKFLOW}💡 Tip: Confirm to engage team coordination${COLOR_RESET}"
        echo -e "${COLOR_WORKFLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${COLOR_RESET}"
    fi
    
    # Specific expert triggers
    if [[ "$prompt_lower" == *"security audit"* ]] || \
       [[ "$prompt_lower" == *"vulnerability"* ]] || \
       [[ "$prompt_lower" == *"penetration test"* ]]; then
        echo -e "${COLOR_SECURITY}🔒 SECURITY EXPERT RECOMMENDED${COLOR_RESET}"
        echo -e "${COLOR_SECURITY}Security-focused analysis detected${COLOR_RESET}"
    fi
    
    if [[ "$prompt_lower" == *"performance"* && "$prompt_lower" == *"optimiz"* ]] || \
       [[ "$prompt_lower" == *"slow"* ]] || \
       [[ "$prompt_lower" == *"bottleneck"* ]]; then
        echo -e "${COLOR_OPTIMIZE}⚡ OPTIMIZATION EXPERT RECOMMENDED${COLOR_RESET}"
        echo -e "${COLOR_OPTIMIZE}Performance analysis needed${COLOR_RESET}"
    fi
    
    # Log the analysis
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Prompt analysis | Domains: $domain_count | Complex: $is_complex" >> "$HOME/.claude/agent-trigger.log"
}

# Main execution
if [ $# -gt 0 ]; then
    analyze_prompt "$1"
fi