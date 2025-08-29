#!/bin/bash
# GitHub MCP Integration Hook

# Source colors
source /Users/bryansparks/.claude/subagent-colors.sh

# Function to create PR from micro-commits
create_pr_from_commits() {
    local branch_name="$1"
    local pr_title="$2"
    local pr_body="$3"
    
    if [ -z "$branch_name" ]; then
        branch_name="mcp/auto-$(date +%Y%m%d-%H%M%S)"
    fi
    
    # Create and switch to new branch
    git checkout -b "$branch_name"
    
    # Push to remote
    git push -u origin "$branch_name"
    
    # Create PR
    gh pr create \
        --title "$pr_title" \
        --body "$pr_body" \
        --draft \
        --label "ai-generated" \
        --label "needs-review"
    
    echo -e "${COLOR_DEVOPS}✓ Pull request created${COLOR_RESET}"
}

# Function to search code across repos
search_code_in_org() {
    local query="$1"
    local org="$2"
    
    echo -e "${COLOR_BACKEND}Searching for: $query${COLOR_RESET}"
    gh search code "$query" --owner "$org" --limit 10
}

# Function to trigger workflow
trigger_workflow() {
    local workflow="$1"
    local ref="${2:-main}"
    
    gh workflow run "$workflow" --ref "$ref"
    echo -e "${COLOR_DEVOPS}✓ Workflow triggered: $workflow${COLOR_RESET}"
}

# Main execution
case "$1" in
    pr)
        create_pr_from_commits "$2" "$3" "$4"
        ;;
    search)
        search_code_in_org "$2" "$3"
        ;;
    workflow)
        trigger_workflow "$2" "$3"
        ;;
    *)
        echo "Usage: $0 {pr|search|workflow} [args...]"
        ;;
esac
