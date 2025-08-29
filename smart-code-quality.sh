#!/bin/bash
# Smart Code Quality Hook - Language-aware, incremental linting

# Source color configuration
source /Users/bryansparks/.claude/subagent-colors.sh

# Configuration
CACHE_DIR="$HOME/.claude/cache/quality"
LAST_CHECK_FILE="$CACHE_DIR/last-check.json"
CONFIG_FILE="$HOME/.claude/hooks-config.json"

# Create cache directory
mkdir -p "$CACHE_DIR"

# Function to get file hash
get_file_hash() {
    if [ -f "$1" ]; then
        if command -v md5sum &> /dev/null; then
            md5sum "$1" | cut -d' ' -f1
        else
            md5 -q "$1" 2>/dev/null || shasum -a 256 "$1" | cut -d' ' -f1
        fi
    fi
}

# Function to check if file needs linting
needs_quality_check() {
    local file="$1"
    local current_hash=$(get_file_hash "$file")
    local cached_hash=""
    
    if [ -f "$LAST_CHECK_FILE" ]; then
        cached_hash=$(grep "\"$file\"" "$LAST_CHECK_FILE" 2>/dev/null | sed 's/.*"hash":"\([^"]*\)".*/\1/')
    fi
    
    if [ "$current_hash" != "$cached_hash" ]; then
        return 0  # Needs check
    else
        return 1  # Already checked
    fi
}

# Function to update cache
update_cache() {
    local file="$1"
    local hash=$(get_file_hash "$file")
    local timestamp=$(date +%s)
    
    # Simple JSON append (in production, use jq)
    echo "{\"file\":\"$file\",\"hash\":\"$hash\",\"timestamp\":$timestamp}" >> "$CACHE_DIR/checks.log"
}

# Function to run language-specific linter
run_quality_check() {
    local file="$1"
    local extension="${file##*.}"
    local filename=$(basename "$file")
    local result=0
    local linter_output=""
    
    echo -e "${COLOR_QA}[QA-TESTING] 🧪 Running smart quality check for: $filename${COLOR_RESET}"
    
    case "$extension" in
        # JavaScript/TypeScript
        js|jsx|ts|tsx)
            if command -v eslint &> /dev/null; then
                echo -e "${COLOR_FRONTEND}  🎨 ESLint checking...${COLOR_RESET}"
                linter_output=$(eslint "$file" --format compact 2>&1)
                result=$?
            elif command -v prettier &> /dev/null; then
                echo -e "${COLOR_FRONTEND}  🎨 Prettier checking...${COLOR_RESET}"
                linter_output=$(prettier --check "$file" 2>&1)
                result=$?
            fi
            ;;
            
        # Python
        py)
            if command -v ruff &> /dev/null; then
                echo -e "${COLOR_BACKEND}  🔧 Ruff checking...${COLOR_RESET}"
                linter_output=$(ruff check "$file" 2>&1)
                result=$?
            elif command -v flake8 &> /dev/null; then
                echo -e "${COLOR_BACKEND}  🔧 Flake8 checking...${COLOR_RESET}"
                linter_output=$(flake8 "$file" 2>&1)
                result=$?
            elif command -v pylint &> /dev/null; then
                echo -e "${COLOR_BACKEND}  🔧 Pylint checking...${COLOR_RESET}"
                linter_output=$(pylint "$file" --output-format=text 2>&1)
                result=$?
            fi
            
            # Also check Black formatting
            if command -v black &> /dev/null; then
                echo -e "${COLOR_BACKEND}  🔧 Black format check...${COLOR_RESET}"
                black --check "$file" 2>&1
            fi
            ;;
            
        # Go
        go)
            if command -v gofmt &> /dev/null; then
                echo -e "${COLOR_BACKEND}  🔧 Go fmt checking...${COLOR_RESET}"
                linter_output=$(gofmt -l "$file" 2>&1)
                if [ -n "$linter_output" ]; then
                    result=1
                fi
            fi
            if command -v golint &> /dev/null; then
                echo -e "${COLOR_BACKEND}  🔧 Golint checking...${COLOR_RESET}"
                golint "$file" 2>&1
            fi
            ;;
            
        # Rust
        rs)
            if command -v rustfmt &> /dev/null; then
                echo -e "${COLOR_BACKEND}  🔧 Rustfmt checking...${COLOR_RESET}"
                rustfmt --check "$file" 2>&1
                result=$?
            fi
            if command -v clippy &> /dev/null; then
                echo -e "${COLOR_BACKEND}  🔧 Clippy checking...${COLOR_RESET}"
                cargo clippy --message-format short 2>&1
            fi
            ;;
            
        # Ruby
        rb)
            if command -v rubocop &> /dev/null; then
                echo -e "${COLOR_BACKEND}  🔧 RuboCop checking...${COLOR_RESET}"
                linter_output=$(rubocop "$file" --format simple 2>&1)
                result=$?
            fi
            ;;
            
        # YAML
        yml|yaml)
            if command -v yamllint &> /dev/null; then
                echo -e "${COLOR_DEVOPS}  🚀 YAML lint checking...${COLOR_RESET}"
                linter_output=$(yamllint "$file" 2>&1)
                result=$?
            fi
            ;;
            
        # CSS/SCSS
        css|scss|sass)
            if command -v stylelint &> /dev/null; then
                echo -e "${COLOR_UX_UI}  💎 Stylelint checking...${COLOR_RESET}"
                linter_output=$(stylelint "$file" 2>&1)
                result=$?
            fi
            ;;
            
        # Markdown
        md)
            if command -v markdownlint &> /dev/null; then
                echo -e "${COLOR_DOCS}  📚 Markdown lint checking...${COLOR_RESET}"
                linter_output=$(markdownlint "$file" 2>&1)
                result=$?
            fi
            ;;
            
        # Shell scripts
        sh|bash)
            if command -v shellcheck &> /dev/null; then
                echo -e "${COLOR_DEVOPS}  🚀 ShellCheck checking...${COLOR_RESET}"
                linter_output=$(shellcheck "$file" 2>&1)
                result=$?
            fi
            ;;
            
        *)
            echo -e "${COLOR_RESET}  ℹ️ No linter configured for .$extension files${COLOR_RESET}"
            return 0
            ;;
    esac
    
    # Display results
    if [ $result -eq 0 ]; then
        echo -e "${COLOR_QA}  ✅ Quality check passed${COLOR_RESET}"
        update_cache "$file"
    else
        echo -e "${COLOR_SECURITY}  ⚠️ Quality issues found:${COLOR_RESET}"
        echo "$linter_output" | head -10
        
        # Suggest expert review
        echo -e "${COLOR_QA}  💡 Consider review by QA-Testing expert${COLOR_RESET}"
        
        # Log for expert analysis
        echo "$linter_output" > "$CACHE_DIR/quality-issues-$(date +%s).log"
    fi
    
    return $result
}

# Main execution
file_path="$1"
operation="$2"  # "write" or "edit"

# Check if quality checks are enabled
if [ -f "$CONFIG_FILE" ]; then
    enabled=$(grep '"quality_checks"' "$CONFIG_FILE" | grep -o 'true\|false')
    if [ "$enabled" == "false" ]; then
        exit 0
    fi
fi

# Only check if file exists and has changed
if [ -f "$file_path" ]; then
    if needs_quality_check "$file_path"; then
        run_quality_check "$file_path"
    else
        echo -e "${COLOR_QA}[QA-TESTING] ✓ File unchanged, skipping quality check${COLOR_RESET}"
    fi
fi