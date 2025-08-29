#!/bin/bash
# complexity-analyzer.sh
# Analyzes task complexity to suggest agent usage

# Source colors if available
if [ -f "/Users/bryansparks/.claude/subagent-colors.sh" ]; then
    source /Users/bryansparks/.claude/subagent-colors.sh
else
    COLOR_BOLD="\033[1m"
    COLOR_GREEN="\033[0;32m"
    COLOR_YELLOW="\033[0;33m"
    COLOR_RED="\033[0;31m"
    COLOR_RESET="\033[0m"
fi

analyze_complexity() {
    local prompt="$1"
    local prompt_lower=$(echo "$prompt" | tr '[:upper:]' '[:lower:]')
    
    # Basic metrics
    local word_count=$(echo "$prompt" | wc -w | tr -d ' ')
    local line_count=$(echo "$prompt" | wc -l | tr -d ' ')
    local char_count=$(echo "$prompt" | wc -c | tr -d ' ')
    
    # Complexity scoring
    local score=0
    local factors=""
    
    # Length indicators
    if [ $word_count -gt 100 ]; then
        ((score+=3))
        factors="$factors lengthy_request(+3)"
    elif [ $word_count -gt 50 ]; then
        ((score+=2))
        factors="$factors moderate_length(+2)"
    elif [ $word_count -gt 25 ]; then
        ((score+=1))
        factors="$factors some_detail(+1)"
    fi
    
    # Multiple lines suggest structured request
    if [ $line_count -gt 5 ]; then
        ((score+=2))
        factors="$factors multi_line(+2)"
    elif [ $line_count -gt 2 ]; then
        ((score+=1))
        factors="$factors structured(+1)"
    fi
    
    # Multiple requirements (counting conjunctions)
    local and_count=$(echo "$prompt_lower" | grep -o " and " | wc -l | tr -d ' ')
    if [ $and_count -gt 3 ]; then
        ((score+=2))
        factors="$factors many_requirements(+2)"
    elif [ $and_count -gt 1 ]; then
        ((score+=1))
        factors="$factors multiple_parts(+1)"
    fi
    
    # Numbered lists suggest multi-step
    if [[ "$prompt" == *"1."*"2."*"3."* ]] || [[ "$prompt" == *"- "*"- "*"- "* ]]; then
        ((score+=3))
        factors="$factors step_by_step(+3)"
    fi
    
    # Action words suggesting complexity
    for word in "analyze" "review" "audit" "implement" "refactor" "optimize" "design" "architect" "evaluate" "assess"; do
        if [[ "$prompt_lower" == *"$word"* ]]; then
            ((score+=1))
            factors="$factors action:$word(+1)"
        fi
    done
    
    # Scope indicators
    if [[ "$prompt_lower" == *"comprehensive"* ]] || \
       [[ "$prompt_lower" == *"thorough"* ]] || \
       [[ "$prompt_lower" == *"complete"* ]] || \
       [[ "$prompt_lower" == *"entire"* ]] || \
       [[ "$prompt_lower" == *"all"* ]]; then
        ((score+=2))
        factors="$factors broad_scope(+2)"
    fi
    
    # Technical depth indicators
    if [[ "$prompt_lower" == *"architecture"* ]] || \
       [[ "$prompt_lower" == *"infrastructure"* ]] || \
       [[ "$prompt_lower" == *"system design"* ]] || \
       [[ "$prompt_lower" == *"scalability"* ]]; then
        ((score+=2))
        factors="$factors technical_depth(+2)"
    fi
    
    # Display complexity assessment
    local bar=""
    local color=""
    local recommendation=""
    
    if [ $score -ge 8 ]; then
        color="$COLOR_RED"
        bar="████████████████████"
        recommendation="🔴 HIGH COMPLEXITY - Workflow orchestrator strongly recommended"
    elif [ $score -ge 5 ]; then
        color="$COLOR_YELLOW"
        bar="████████████░░░░░░░░"
        recommendation="🟡 MEDIUM COMPLEXITY - Domain expert(s) would be helpful"
    elif [ $score -ge 3 ]; then
        color="$COLOR_GREEN"
        bar="████████░░░░░░░░░░░░"
        recommendation="🟢 LOW-MEDIUM - Consider expert for best results"
    else
        color="$COLOR_GREEN"
        bar="████░░░░░░░░░░░░░░░░"
        recommendation="⚪ SIMPLE - Direct handling appropriate"
    fi
    
    # Only show for non-trivial tasks
    if [ $score -ge 3 ]; then
        echo -e "${color}📊 Complexity Analysis${COLOR_RESET}"
        echo -e "${color}Score: $score/15 $bar${COLOR_RESET}"
        echo -e "${color}$recommendation${COLOR_RESET}"
        
        # Show factors in verbose mode (optional)
        if [ "$CLAUDE_HOOKS_VERBOSE" = "true" ]; then
            echo -e "${color}Factors: $factors${COLOR_RESET}"
        fi
    fi
    
    # Log the analysis
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Complexity | Score: $score | Words: $word_count | Lines: $line_count" >> "$HOME/.claude/complexity-analysis.log"
}

# Main execution
if [ $# -gt 0 ]; then
    analyze_complexity "$1"
fi