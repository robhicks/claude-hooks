#!/bin/bash
# Hook to invoke expert subagent reviews when appropriate

# Source color configuration
source /Users/bryansparks/.claude/subagent-colors.sh

# Detect which expert review is needed based on file changes
detect_review_needed() {
    local file_path="$1"
    local experts_needed=""
    
    # Architecture changes
    if [[ "$file_path" == *"architecture"* ]] || \
       [[ "$file_path" == *"system"* ]] || \
       [[ "$file_path" == *"design"* ]]; then
        experts_needed="$experts_needed cto-architect"
    fi
    
    # Test file changes
    if [[ "$file_path" == *"test"* ]] || \
       [[ "$file_path" == *"spec"* ]] || \
       [[ "$file_path" == *.test.* ]]; then
        experts_needed="$experts_needed qa-testing"
    fi
    
    # Documentation changes
    if [[ "$file_path" == *.md ]] || \
       [[ "$file_path" == *"docs"* ]] || \
       [[ "$file_path" == *"README"* ]]; then
        experts_needed="$experts_needed documentation"
    fi
    
    # Frontend changes
    if [[ "$file_path" == *.tsx ]] || \
       [[ "$file_path" == *.jsx ]] || \
       [[ "$file_path" == *.css ]] || \
       [[ "$file_path" == *"frontend"* ]] || \
       [[ "$file_path" == *"components"* ]]; then
        experts_needed="$experts_needed frontend-ux-engineer"
    fi
    
    # Backend changes
    if [[ "$file_path" == *.py ]] || \
       [[ "$file_path" == *.go ]] || \
       [[ "$file_path" == *.java ]] || \
       [[ "$file_path" == *.rb ]] || \
       [[ "$file_path" == *.rs ]] || \
       [[ "$file_path" == *"backend"* ]] || \
       [[ "$file_path" == *"api"* ]] || \
       [[ "$file_path" == *"models"* ]] || \
       [[ "$file_path" == *"database"* ]] || \
       [[ "$file_path" == *"routes"* ]] || \
       [[ "$file_path" == *"controllers"* ]] || \
       [[ "$file_path" == *"services"* ]] || \
       [[ "$file_path" == *"repository"* ]]; then
        experts_needed="$experts_needed backend-engineer"
    fi
    
    # Security-sensitive files
    if [[ "$file_path" == *"auth"* ]] || \
       [[ "$file_path" == *"security"* ]] || \
       [[ "$file_path" == *"crypto"* ]] || \
       [[ "$file_path" == *.env* ]]; then
        experts_needed="$experts_needed security"
    fi
    
    # Performance-critical paths
    if [[ "$file_path" == *"cache"* ]] || \
       [[ "$file_path" == *"performance"* ]] || \
       [[ "$file_path" == *"optimize"* ]] || \
       [[ "$file_path" == *"worker"* ]]; then
        experts_needed="$experts_needed optimization"
    fi
    
    # Workflow and orchestration files
    if [[ "$file_path" == *"workflow"* ]] || \
       [[ "$file_path" == *"orchestr"* ]] || \
       [[ "$file_path" == *"pipeline"* ]] || \
       [[ "$file_path" == *"state"* ]]; then
        experts_needed="$experts_needed workflow-orchestrator"
    fi
    
    # DevOps and deployment files
    if [[ "$file_path" == *"deploy"* ]] || \
       [[ "$file_path" == *"ci"* ]] || \
       [[ "$file_path" == *"docker"* ]] || \
       [[ "$file_path" == *"kubernetes"* ]] || \
       [[ "$file_path" == *.yml ]] || \
       [[ "$file_path" == *.yaml ]]; then
        experts_needed="$experts_needed devops"
    fi
    
    # UX/UI files
    if [[ "$file_path" == *"design"* ]] || \
       [[ "$file_path" == *"style"* ]] || \
       [[ "$file_path" == *"theme"* ]] || \
       [[ "$file_path" == *"layout"* ]] || \
       [[ "$file_path" == *.scss ]] || \
       [[ "$file_path" == *.sass ]]; then
        experts_needed="$experts_needed frontend-ux-engineer"
    fi
    
    # Bug-related files
    if [[ "$file_path" == *"fix"* ]] || \
       [[ "$file_path" == *"bug"* ]] || \
       [[ "$file_path" == *"issue"* ]] || \
       [[ "$file_path" == *"error"* ]] || \
       [[ "$file_path" == *"exception"* ]]; then
        experts_needed="$experts_needed bug-triage"
    fi
    
    echo "$experts_needed"
}

# Main execution
file_path="$1"
experts=$(detect_review_needed "$file_path")

if [ -n "$experts" ]; then
    # Display colored recommendations for each expert
    for expert in $experts; do
        case "$expert" in
            "cto-architect")
                echo -e "${COLOR_CTO}[CTO-ARCHITECT] 🏗️ Architecture review recommended${COLOR_RESET}"
                ;;
            "qa-testing")
                echo -e "${COLOR_QA}[QA-TESTING] 🧪 Test coverage review recommended${COLOR_RESET}"
                ;;
            "documentation")
                echo -e "${COLOR_DOCS}[DOCUMENTATION] 📚 Documentation review recommended${COLOR_RESET}"
                ;;
            "frontend-ux-engineer")
                echo -e "${COLOR_FRONTEND}[FRONTEND-UX] 🎨 Frontend & UX review recommended${COLOR_RESET}"
                ;;
            "security")
                echo -e "${COLOR_SECURITY}[SECURITY] 🔒 Security review recommended${COLOR_RESET}"
                ;;
            "optimization")
                echo -e "${COLOR_OPTIMIZE}[OPTIMIZATION] ⚡ Performance review recommended${COLOR_RESET}"
                ;;
            "workflow-orchestrator")
                echo -e "${COLOR_WORKFLOW}[WORKFLOW-ORCHESTRATOR] 🎯 Workflow coordination review recommended${COLOR_RESET}"
                ;;
            "devops")
                echo -e "${COLOR_DEVOPS}[DEVOPS] 🚀 Deployment/infrastructure review recommended${COLOR_RESET}"
                ;;
            "bug-triage")
                echo -e "${COLOR_BUG}[BUG-TRIAGE] 🐛 Bug analysis recommended${COLOR_RESET}"
                ;;
            "backend-engineer")
                echo -e "${COLOR_BACKEND}[BACKEND-ENGINEER] 🔧 Backend architecture review recommended${COLOR_RESET}"
                ;;
        esac
    done
    
    echo "💡 Tip: Use 'Review this with [expert] perspective' to invoke specialized analysis"
    
    # Log recommendation
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] File: $file_path | Experts: $experts" >> "$HOME/.claude/expert-recommendations.log"
fi