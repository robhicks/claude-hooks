#!/bin/bash
# Incremental Type Checking Hook - Only checks changed files

# Source color configuration
source /Users/bryansparks/.claude/subagent-colors.sh

# Configuration
CACHE_DIR="$HOME/.claude/cache/types"
CHANGED_FILES="$CACHE_DIR/changed-files.txt"
TYPE_ERRORS_LOG="$CACHE_DIR/type-errors.log"
CONFIG_FILE="$HOME/.claude/hooks-config.json"

# Create cache directory
mkdir -p "$CACHE_DIR"

# Function to track changed files
track_changed_file() {
    local file="$1"
    
    # Add to changed files list if not already there
    if [ ! -f "$CHANGED_FILES" ] || ! grep -q "^$file$" "$CHANGED_FILES"; then
        echo "$file" >> "$CHANGED_FILES"
    fi
}

# Function to run TypeScript type checking
check_typescript() {
    local file="$1"
    local project_root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
    
    echo -e "${COLOR_FRONTEND}[FRONTEND-DEV] 🎨 TypeScript type checking: $(basename "$file")${COLOR_RESET}"
    
    # Check if tsconfig.json exists
    if [ -f "$project_root/tsconfig.json" ]; then
        # Run type check only on the specific file
        cd "$project_root"
        local output=$(npx tsc --noEmit --skipLibCheck --incremental --tsBuildInfoFile "$CACHE_DIR/tsconfig.tsbuildinfo" 2>&1 | grep "$file")
        local result=$?
        
        if [ -z "$output" ]; then
            echo -e "${COLOR_FRONTEND}  ✅ No type errors${COLOR_RESET}"
            return 0
        else
            echo -e "${COLOR_SECURITY}  ❌ Type errors found:${COLOR_RESET}"
            echo "$output" | head -5
            echo "$output" > "$TYPE_ERRORS_LOG"
            
            # Trigger Bug Triage expert
            echo -e "${COLOR_BUG}[BUG-TRIAGE] 🐛 Type errors detected - consider bug triage analysis${COLOR_RESET}"
            return 1
        fi
    else
        echo -e "${COLOR_FRONTEND}  ℹ️ No tsconfig.json found${COLOR_RESET}"
        return 0
    fi
}

# Function to run Python type checking
check_python() {
    local file="$1"
    
    echo -e "${COLOR_BACKEND}[BACKEND-ENGINEER] 🔧 Python type checking: $(basename "$file")${COLOR_RESET}"
    
    if command -v mypy &> /dev/null; then
        # Run mypy with cache for incremental checking
        local output=$(mypy "$file" --cache-dir "$CACHE_DIR/mypy" --incremental --no-error-summary 2>&1)
        local result=$?
        
        if [ $result -eq 0 ]; then
            echo -e "${COLOR_BACKEND}  ✅ No type errors${COLOR_RESET}"
            return 0
        else
            echo -e "${COLOR_SECURITY}  ❌ Type errors found:${COLOR_RESET}"
            echo "$output" | grep -E "error:|note:" | head -5
            echo "$output" > "$TYPE_ERRORS_LOG"
            
            # Trigger Bug Triage expert
            echo -e "${COLOR_BUG}[BUG-TRIAGE] 🐛 Type errors detected - consider bug triage analysis${COLOR_RESET}"
            return 1
        fi
    elif command -v pyright &> /dev/null; then
        # Alternative: use pyright
        local output=$(pyright "$file" 2>&1)
        local result=$?
        
        if echo "$output" | grep -q "0 errors"; then
            echo -e "${COLOR_BACKEND}  ✅ No type errors${COLOR_RESET}"
            return 0
        else
            echo -e "${COLOR_SECURITY}  ❌ Type errors found${COLOR_RESET}"
            echo "$output" | grep -E "error:" | head -5
            return 1
        fi
    else
        echo -e "${COLOR_BACKEND}  ℹ️ No Python type checker installed (install mypy or pyright)${COLOR_RESET}"
        return 0
    fi
}

# Function to run Go type checking
check_go() {
    local file="$1"
    local dir=$(dirname "$file")
    
    echo -e "${COLOR_BACKEND}[BACKEND-ENGINEER] 🔧 Go type checking: $(basename "$file")${COLOR_RESET}"
    
    # Go's compiler does type checking
    cd "$dir"
    local output=$(go build -o /dev/null "$file" 2>&1)
    local result=$?
    
    if [ $result -eq 0 ]; then
        echo -e "${COLOR_BACKEND}  ✅ No type errors${COLOR_RESET}"
        return 0
    else
        echo -e "${COLOR_SECURITY}  ❌ Type/compilation errors found:${COLOR_RESET}"
        echo "$output" | head -5
        echo -e "${COLOR_BUG}[BUG-TRIAGE] 🐛 Compilation errors detected${COLOR_RESET}"
        return 1
    fi
}

# Function to run Java type checking
check_java() {
    local file="$1"
    
    echo -e "${COLOR_BACKEND}[BACKEND-ENGINEER] 🔧 Java type checking: $(basename "$file")${COLOR_RESET}"
    
    if command -v javac &> /dev/null; then
        local output=$(javac -Xlint:all -d "$CACHE_DIR/java" "$file" 2>&1)
        local result=$?
        
        if [ $result -eq 0 ]; then
            echo -e "${COLOR_BACKEND}  ✅ No type errors${COLOR_RESET}"
            return 0
        else
            echo -e "${COLOR_SECURITY}  ❌ Type/compilation errors found:${COLOR_RESET}"
            echo "$output" | head -5
            return 1
        fi
    else
        echo -e "${COLOR_BACKEND}  ℹ️ Java compiler not found${COLOR_RESET}"
        return 0
    fi
}

# Function to run Rust type checking
check_rust() {
    local file="$1"
    
    echo -e "${COLOR_BACKEND}[BACKEND-ENGINEER] 🔧 Rust type checking: $(basename "$file")${COLOR_RESET}"
    
    if command -v rustc &> /dev/null; then
        # Use cargo check for incremental compilation
        local project_root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
        if [ -f "$project_root/Cargo.toml" ]; then
            cd "$project_root"
            local output=$(cargo check --message-format short 2>&1 | grep "$file")
            
            if [ -z "$output" ]; then
                echo -e "${COLOR_BACKEND}  ✅ No type errors${COLOR_RESET}"
                return 0
            else
                echo -e "${COLOR_SECURITY}  ❌ Type errors found:${COLOR_RESET}"
                echo "$output" | head -5
                return 1
            fi
        fi
    else
        echo -e "${COLOR_BACKEND}  ℹ️ Rust compiler not found${COLOR_RESET}"
        return 0
    fi
}

# Main type checking function
run_type_check() {
    local file="$1"
    local extension="${file##*.}"
    
    # Skip if type checking is disabled
    if [ -f "$CONFIG_FILE" ]; then
        enabled=$(grep '"type_checking"' "$CONFIG_FILE" | grep -o 'true\|false')
        if [ "$enabled" == "false" ]; then
            return 0
        fi
    fi
    
    echo -e "${COLOR_CTO}[CTO-ARCHITECT] 🏗️ Incremental type checking initiated${COLOR_RESET}"
    
    case "$extension" in
        ts|tsx)
            check_typescript "$file"
            ;;
        py)
            check_python "$file"
            ;;
        go)
            check_go "$file"
            ;;
        java)
            check_java "$file"
            ;;
        rs)
            check_rust "$file"
            ;;
        js|jsx)
            # For JavaScript, we can use TypeScript compiler with allowJs
            if [ -f "$(git rev-parse --show-toplevel 2>/dev/null || pwd)/tsconfig.json" ]; then
                check_typescript "$file"
            else
                echo -e "${COLOR_FRONTEND}  ℹ️ No type checking for plain JavaScript${COLOR_RESET}"
            fi
            ;;
        *)
            # No type checking for this file type
            return 0
            ;;
    esac
}

# Batch type checking function (for multiple files)
batch_type_check() {
    if [ -f "$CHANGED_FILES" ]; then
        echo -e "${COLOR_CTO}[CTO-ARCHITECT] 🏗️ Batch type checking changed files${COLOR_RESET}"
        
        while IFS= read -r file; do
            if [ -f "$file" ]; then
                run_type_check "$file"
            fi
        done < "$CHANGED_FILES"
        
        # Clear changed files after batch check
        > "$CHANGED_FILES"
    fi
}

# Main execution
file_path="$1"
operation="$2"

if [ "$operation" == "batch" ]; then
    batch_type_check
elif [ -f "$file_path" ]; then
    track_changed_file "$file_path"
    run_type_check "$file_path"
fi