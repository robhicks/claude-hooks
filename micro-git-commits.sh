#!/bin/bash
# Micro Git Commits Hook - Automatic commits with AI-generated messages

# Source color configuration
source /Users/bryansparks/.claude/subagent-colors.sh

# Configuration
CACHE_DIR="$HOME/.claude/cache/git"
COMMIT_LOG="$CACHE_DIR/commit-history.log"
CONFIG_FILE="$HOME/.claude/hooks-config.json"
STAGED_FILES="$CACHE_DIR/staged-files.txt"

# Create cache directory
mkdir -p "$CACHE_DIR"

# Function to check if we're in a git repository
check_git_repo() {
    if ! git rev-parse --git-dir > /dev/null 2>&1; then
        return 1
    fi
    return 0
}

# Function to generate commit message based on changes
generate_commit_message() {
    local file="$1"
    local operation="$2"
    local extension="${file##*.}"
    local filename=$(basename "$file")
    local dirname=$(basename $(dirname "$file"))
    
    # Get diff statistics
    local additions=$(git diff --cached --numstat "$file" 2>/dev/null | awk '{print $1}')
    local deletions=$(git diff --cached --numstat "$file" 2>/dev/null | awk '{print $2}')
    
    # Analyze the type of change
    local change_type=""
    local component=""
    local description=""
    
    # Determine change type based on diff
    if [ "$operation" == "create" ] || [ ! -f "$file" ]; then
        change_type="feat"
        description="add new"
    elif [ "$additions" -gt "$deletions" ]; then
        change_type="feat"
        description="enhance"
    elif [ "$deletions" -gt "$additions" ]; then
        change_type="refactor"
        description="simplify"
    else
        change_type="fix"
        description="update"
    fi
    
    # Determine component based on file location and type
    case "$extension" in
        py)
            component="backend"
            if [[ "$file" == *"test"* ]]; then
                change_type="test"
                component="tests"
            elif [[ "$file" == *"api"* ]]; then
                component="api"
            elif [[ "$file" == *"model"* ]]; then
                component="models"
            fi
            ;;
        ts|tsx|js|jsx)
            component="frontend"
            if [[ "$file" == *"test"* ]]; then
                change_type="test"
                component="tests"
            elif [[ "$file" == *"component"* ]]; then
                component="components"
            fi
            ;;
        css|scss|sass)
            change_type="style"
            component="styles"
            ;;
        md)
            change_type="docs"
            component="documentation"
            ;;
        yml|yaml)
            change_type="chore"
            component="config"
            ;;
        sh|bash)
            change_type="chore"
            component="scripts"
            ;;
        *)
            component="$dirname"
            ;;
    esac
    
    # Build commit message
    local message="${change_type}(${component}): ${description} ${filename}"
    
    # Add statistics if significant
    if [ "$additions" -gt 10 ] || [ "$deletions" -gt 10 ]; then
        message="$message (+${additions}/-${deletions})"
    fi
    
    echo "$message"
}

# Function to create micro commit
create_micro_commit() {
    local file="$1"
    local operation="$2"
    
    if ! check_git_repo; then
        return 0
    fi
    
    # Check if micro commits are enabled
    if [ -f "$CONFIG_FILE" ]; then
        enabled=$(grep '"micro_commits"' "$CONFIG_FILE" | grep -o 'true\|false')
        if [ "$enabled" == "false" ]; then
            return 0
        fi
    fi
    
    echo -e "${COLOR_DEVOPS}[DEVOPS] 🚀 Creating micro commit${COLOR_RESET}"
    
    # Stage the file
    git add "$file" 2>/dev/null
    
    # Check if there are changes to commit
    if ! git diff --cached --quiet "$file" 2>/dev/null; then
        # Generate commit message
        local commit_msg=$(generate_commit_message "$file" "$operation")
        
        # Create the commit
        git commit -m "$commit_msg" --no-verify > /dev/null 2>&1
        local result=$?
        
        if [ $result -eq 0 ]; then
            echo -e "${COLOR_DEVOPS}  ✅ Micro commit: $commit_msg${COLOR_RESET}"
            
            # Log the commit
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] $commit_msg" >> "$COMMIT_LOG"
            
            # Track for potential squashing later
            echo "$file" >> "$STAGED_FILES"
        else
            echo -e "${COLOR_OPTIMIZE}  ℹ️ No changes to commit for $file${COLOR_RESET}"
        fi
    else
        echo -e "${COLOR_OPTIMIZE}  ℹ️ File already committed or no changes${COLOR_RESET}"
    fi
}

# Function to create batch commit for multiple files
create_batch_commit() {
    local files=("$@")
    local message_parts=()
    local change_types=()
    local components=()
    
    echo -e "${COLOR_DEVOPS}[DEVOPS] 🚀 Creating batch micro commit${COLOR_RESET}"
    
    # Analyze all files
    for file in "${files[@]}"; do
        if [ -f "$file" ]; then
            git add "$file" 2>/dev/null
            local msg=$(generate_commit_message "$file" "edit")
            local type=$(echo "$msg" | cut -d'(' -f1)
            local component=$(echo "$msg" | cut -d'(' -f2 | cut -d')' -f1)
            
            # Track unique types and components
            if [[ ! " ${change_types[@]} " =~ " ${type} " ]]; then
                change_types+=("$type")
            fi
            if [[ ! " ${components[@]} " =~ " ${component} " ]]; then
                components+=("$component")
            fi
        fi
    done
    
    # Build batch commit message
    local batch_msg=""
    if [ ${#change_types[@]} -eq 1 ]; then
        batch_msg="${change_types[0]}"
    else
        batch_msg="chore"
    fi
    
    if [ ${#components[@]} -eq 1 ]; then
        batch_msg="$batch_msg(${components[0]})"
    else
        batch_msg="$batch_msg(multiple)"
    fi
    
    batch_msg="$batch_msg: update ${#files[@]} files"
    
    # Create the commit
    if ! git diff --cached --quiet 2>/dev/null; then
        git commit -m "$batch_msg" --no-verify > /dev/null 2>&1
        if [ $? -eq 0 ]; then
            echo -e "${COLOR_DEVOPS}  ✅ Batch commit: $batch_msg${COLOR_RESET}"
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] BATCH: $batch_msg" >> "$COMMIT_LOG"
        fi
    fi
}

# Function to squash micro commits at feature completion
squash_micro_commits() {
    local feature_name="$1"
    
    if ! check_git_repo; then
        return 0
    fi
    
    echo -e "${COLOR_WORKFLOW}[WORKFLOW-ORCHESTRATOR] 🎯 Preparing to squash micro commits${COLOR_RESET}"
    
    # Count commits since last feature
    local commit_count=$(git log --oneline -20 | grep -c "^")
    
    if [ $commit_count -gt 5 ]; then
        echo -e "${COLOR_WORKFLOW}  📊 Found $commit_count micro commits${COLOR_RESET}"
        echo -e "${COLOR_WORKFLOW}  💡 Run 'git rebase -i HEAD~$commit_count' to squash${COLOR_RESET}"
        echo -e "${COLOR_WORKFLOW}  📝 Suggested message: 'feat: $feature_name'${COLOR_RESET}"
        
        # Save squash suggestion
        echo "SQUASH_SUGGESTION: $commit_count commits for '$feature_name'" >> "$COMMIT_LOG"
    fi
}

# Function to show commit statistics
show_commit_stats() {
    if [ -f "$COMMIT_LOG" ]; then
        local today_commits=$(grep "$(date '+%Y-%m-%d')" "$COMMIT_LOG" | wc -l)
        echo -e "${COLOR_DEVOPS}  📊 Today's micro commits: $today_commits${COLOR_RESET}"
    fi
}

# Main execution
file_path="$1"
operation="$2"

case "$operation" in
    "write"|"edit"|"create")
        create_micro_commit "$file_path" "$operation"
        show_commit_stats
        ;;
    "batch")
        shift 2
        create_batch_commit "$@"
        ;;
    "squash")
        squash_micro_commits "$file_path"
        ;;
    "stats")
        show_commit_stats
        ;;
    *)
        # Default to single file commit
        if [ -f "$file_path" ]; then
            create_micro_commit "$file_path" "edit"
        fi
        ;;
esac