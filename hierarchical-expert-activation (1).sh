#!/bin/bash
# Hierarchical Expert Activation System with Thresholds

# Source color configuration
source /Users/bryansparks/.claude/subagent-colors.sh

# Configuration
CONFIG_FILE="/Users/bryansparks/.claude/expert-hierarchy.json"
ACTIVATION_LOG="/Users/bryansparks/.claude/cache/activation.log"

# Expert hierarchy levels
STRATEGIC_EXPERTS="cto-architect workflow-orchestrator"
TECHNICAL_EXPERTS="backend-engineer frontend-ux-engineer ai-ml-engineer data-engineer devops"
QUALITY_EXPERTS="qa-testing-engineer security optimization"
SUPPORT_EXPERTS="documentation"

# Function to determine task complexity
assess_task_complexity() {
    local task="$1"
    local file_count="$2"
    local expert_count=0
    
    # Count potential experts needed based on keywords
    if echo "$task" | grep -qiE "architect|design|system|scalab|pattern"; then
        ((expert_count++))
    fi
    if echo "$task" | grep -qiE "api|backend|database|server|endpoint"; then
        ((expert_count++))
    fi
    if echo "$task" | grep -qiE "frontend|ui|ux|component|react|vue"; then
        ((expert_count++))
    fi
    if echo "$task" | grep -qiE "test|qa|bug|quality|coverage"; then
        ((expert_count++))
    fi
    if echo "$task" | grep -qiE "security|auth|encrypt|vulnerab"; then
        ((expert_count++))
    fi
    if echo "$task" | grep -qiE "ai|ml|llm|rag|embed|vector"; then
        ((expert_count++))
    fi
    if echo "$task" | grep -qiE "data|etl|pipeline|schema|query"; then
        ((expert_count++))
    fi
    if echo "$task" | grep -qiE "deploy|ci|cd|docker|kubernetes"; then
        ((expert_count++))
    fi
    
    # Adjust based on file count
    if [ "$file_count" -gt 5 ]; then
        ((expert_count+=2))
    elif [ "$file_count" -gt 2 ]; then
        ((expert_count++))
    fi
    
    echo $expert_count
}

# Function to determine activation threshold
get_activation_threshold() {
    local complexity="$1"
    
    if [ $complexity -le 1 ]; then
        echo "MINIMAL"    # 1 expert max
    elif [ $complexity -le 2 ]; then
        echo "SIMPLE"     # 2 experts max
    elif [ $complexity -le 3 ]; then
        echo "STANDARD"   # 3 experts max
    elif [ $complexity -le 5 ]; then
        echo "COMPLEX"    # 5 experts max, use orchestrator
    else
        echo "ENTERPRISE" # All experts, full orchestration
    fi
}

# Function to activate experts hierarchically
activate_experts_hierarchical() {
    local task="$1"
    local threshold="$2"
    local file_path="$3"
    local activated_experts=()
    
    echo -e "${COLOR_WORKFLOW}[WORKFLOW-ORCHESTRATOR] 🎯 Hierarchical Expert Activation${COLOR_RESET}"
    echo -e "${COLOR_WORKFLOW}Complexity: $threshold${COLOR_RESET}"
    
    case "$threshold" in
        "MINIMAL")
            # Only activate the most relevant single expert
            if [[ "$file_path" == *.py ]] || [[ "$task" == *"backend"* ]]; then
                activated_experts+=("backend-engineer")
            elif [[ "$file_path" == *.tsx ]] || [[ "$file_path" == *.jsx ]] || [[ "$task" == *"frontend"* ]]; then
                activated_experts+=("frontend-ux-engineer")
            elif [[ "$task" == *"test"* ]]; then
                activated_experts+=("qa-testing-engineer")
            else
                activated_experts+=("cto-architect")
            fi
            ;;
            
        "SIMPLE")
            # Activate primary expert + one support expert
            # Primary expert based on file/task
            if [[ "$task" == *"design"* ]] || [[ "$task" == *"architect"* ]]; then
                activated_experts+=("cto-architect")
            fi
            
            if [[ "$file_path" == *.py ]] || [[ "$file_path" == *.go ]]; then
                activated_experts+=("backend-engineer")
            elif [[ "$file_path" == *.tsx ]] || [[ "$file_path" == *.css ]]; then
                activated_experts+=("frontend-ux-engineer")
            fi
            
            # Add quality expert if needed
            if [[ "$task" == *"test"* ]] || [[ "$task" == *"bug"* ]]; then
                activated_experts+=("qa-testing-engineer")
            fi
            ;;
            
        "STANDARD")
            # Activate up to 3 experts
            # Strategic level first
            if [[ "$task" == *"architect"* ]] || [[ "$task" == *"design"* ]]; then
                activated_experts+=("cto-architect")
            fi
            
            # Technical level
            if [[ "$file_path" == *.py ]] || [[ "$task" == *"api"* ]]; then
                activated_experts+=("backend-engineer")
            fi
            if [[ "$file_path" == *.tsx ]] || [[ "$task" == *"ui"* ]]; then
                activated_experts+=("frontend-ux-engineer")
            fi
            if [[ "$task" == *"ai"* ]] || [[ "$task" == *"rag"* ]]; then
                activated_experts+=("ai-ml-engineer")
            fi
            if [[ "$task" == *"database"* ]] || [[ "$task" == *"query"* ]]; then
                activated_experts+=("data-engineer")
            fi
            
            # Quality level (if room)
            if [ ${#activated_experts[@]} -lt 3 ]; then
                if [[ "$task" == *"test"* ]]; then
                    activated_experts+=("qa-testing-engineer")
                elif [[ "$task" == *"security"* ]]; then
                    activated_experts+=("security")
                fi
            fi
            ;;
            
        "COMPLEX")
            # Use workflow orchestrator + up to 5 experts
            activated_experts+=("workflow-orchestrator")
            
            # Add strategic expert
            activated_experts+=("cto-architect")
            
            # Add relevant technical experts
            if [[ "$task" == *"backend"* ]] || [[ "$file_path" == *.py ]]; then
                activated_experts+=("backend-engineer")
            fi
            if [[ "$task" == *"frontend"* ]] || [[ "$file_path" == *.tsx ]]; then
                activated_experts+=("frontend-ux-engineer")
            fi
            if [[ "$task" == *"ai"* ]] || [[ "$task" == *"ml"* ]]; then
                activated_experts+=("ai-ml-engineer")
            fi
            if [[ "$task" == *"data"* ]]; then
                activated_experts+=("data-engineer")
            fi
            
            # Add quality experts
            activated_experts+=("qa-testing-engineer")
            ;;
            
        "ENTERPRISE")
            # Full orchestration with all relevant experts
            echo -e "${COLOR_WORKFLOW}  🚨 Enterprise-level task detected${COLOR_RESET}"
            activated_experts+=("workflow-orchestrator")
            activated_experts+=("cto-architect")
            
            # Activate all relevant experts based on task
            for expert in $TECHNICAL_EXPERTS $QUALITY_EXPERTS; do
                activated_experts+=("$expert")
            done
            ;;
    esac
    
    # Display activation plan
    echo -e "${COLOR_CTO}[CTO-ARCHITECT] 🏗️ Expert Activation Plan:${COLOR_RESET}"
    for expert in "${activated_experts[@]}"; do
        case "$expert" in
            "cto-architect")
                echo -e "${COLOR_CTO}  ✓ CTO/Architect (Strategic)${COLOR_RESET}"
                ;;
            "backend-engineer")
                echo -e "${COLOR_BACKEND}  ✓ Backend Engineer (Technical)${COLOR_RESET}"
                ;;
            "frontend-ux-engineer")
                echo -e "${COLOR_FRONTEND}  ✓ Frontend-UX Engineer (Technical)${COLOR_RESET}"
                ;;
            "ai-ml-engineer")
                echo -e "${COLOR_WORKFLOW}  ✓ AI/ML Engineer (Technical)${COLOR_RESET}"
                ;;
            "data-engineer")
                echo -e "${COLOR_UX_UI}  ✓ Data Engineer (Technical)${COLOR_RESET}"
                ;;
            "qa-testing-engineer")
                echo -e "${COLOR_QA}  ✓ QA/Testing Engineer (Quality)${COLOR_RESET}"
                ;;
            "security")
                echo -e "${COLOR_SECURITY}  ✓ Security Expert (Quality)${COLOR_RESET}"
                ;;
            "optimization")
                echo -e "${COLOR_OPTIMIZE}  ✓ Optimization Expert (Quality)${COLOR_RESET}"
                ;;
            "devops")
                echo -e "${COLOR_DEVOPS}  ✓ DevOps Expert (Technical)${COLOR_RESET}"
                ;;
            "documentation")
                echo -e "${COLOR_DOCS}  ✓ Documentation Expert (Support)${COLOR_RESET}"
                ;;
            "workflow-orchestrator")
                echo -e "${COLOR_WORKFLOW}  ✓ Workflow Orchestrator (Coordination)${COLOR_RESET}"
                ;;
        esac
    done
    
    # Log activation
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Task: $task | Threshold: $threshold | Experts: ${activated_experts[*]}" >> "$ACTIVATION_LOG"
    
    # Return activated experts
    echo "${activated_experts[@]}"
}

# Function to check if workflow orchestrator is needed
needs_orchestrator() {
    local expert_count="$1"
    
    if [ $expert_count -ge 3 ]; then
        echo "true"
    else
        echo "false"
    fi
}

# Function to route task to experts
route_to_experts() {
    local task="$1"
    local experts="$2"
    
    echo -e "${COLOR_WORKFLOW}[WORKFLOW-ORCHESTRATOR] 🎯 Routing task to experts${COLOR_RESET}"
    
    # Create execution order based on hierarchy
    local strategic=""
    local technical=""
    local quality=""
    local support=""
    
    for expert in $experts; do
        if [[ "$STRATEGIC_EXPERTS" == *"$expert"* ]]; then
            strategic="$strategic $expert"
        elif [[ "$TECHNICAL_EXPERTS" == *"$expert"* ]]; then
            technical="$technical $expert"
        elif [[ "$QUALITY_EXPERTS" == *"$expert"* ]]; then
            quality="$quality $expert"
        elif [[ "$SUPPORT_EXPERTS" == *"$expert"* ]]; then
            support="$support $expert"
        fi
    done
    
    # Execute in hierarchical order
    echo -e "${COLOR_WORKFLOW}Execution Order:${COLOR_RESET}"
    
    if [ -n "$strategic" ]; then
        echo -e "${COLOR_CTO}  1. Strategic: $strategic${COLOR_RESET}"
    fi
    if [ -n "$technical" ]; then
        echo -e "${COLOR_BACKEND}  2. Technical: $technical${COLOR_RESET}"
    fi
    if [ -n "$quality" ]; then
        echo -e "${COLOR_QA}  3. Quality: $quality${COLOR_RESET}"
    fi
    if [ -n "$support" ]; then
        echo -e "${COLOR_DOCS}  4. Support: $support${COLOR_RESET}"
    fi
}

# Main execution
task="$1"
file_path="$2"
file_count="${3:-1}"

# Assess complexity
complexity=$(assess_task_complexity "$task" "$file_count")
threshold=$(get_activation_threshold $complexity)

# Activate experts based on threshold
experts=$(activate_experts_hierarchical "$task" "$threshold" "$file_path")

# Check if orchestrator is needed
expert_array=($experts)
if [ "${#expert_array[@]}" -ge 3 ]; then
    echo -e "${COLOR_WORKFLOW}[WORKFLOW-ORCHESTRATOR] 🎯 Orchestrator activated for ${#expert_array[@]} experts${COLOR_RESET}"
    route_to_experts "$task" "$experts"
fi

# Show efficiency metrics
echo ""
echo -e "${COLOR_OPTIMIZE}[OPTIMIZATION] ⚡ Efficiency Metrics:${COLOR_RESET}"
echo -e "${COLOR_OPTIMIZE}  • Experts activated: ${#expert_array[@]}${COLOR_RESET}"
echo -e "${COLOR_OPTIMIZE}  • Complexity level: $threshold${COLOR_RESET}"
echo -e "${COLOR_OPTIMIZE}  • Orchestrator needed: $(needs_orchestrator ${#expert_array[@]})${COLOR_RESET}"