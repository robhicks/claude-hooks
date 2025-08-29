#!/bin/bash
# Affected Test Runner Hook - Dependency-aware testing

# Source color configuration
source /Users/bryansparks/.claude/subagent-colors.sh

# Configuration
CACHE_DIR="$HOME/.claude/cache/tests"
DEPENDENCY_MAP="$CACHE_DIR/dependency-map.json"
TEST_RESULTS="$CACHE_DIR/test-results.log"
CONFIG_FILE="$HOME/.claude/hooks-config.json"
AFFECTED_TESTS="$CACHE_DIR/affected-tests.txt"

# Create cache directory
mkdir -p "$CACHE_DIR"

# Function to find test files for a source file
find_related_tests() {
    local source_file="$1"
    local basename=$(basename "$source_file" | sed 's/\.[^.]*$//')
    local dirname=$(dirname "$source_file")
    local tests=()
    
    # Common test file patterns
    local patterns=(
        "${basename}.test.*"
        "${basename}.spec.*"
        "test_${basename}.*"
        "${basename}_test.*"
        "test-${basename}.*"
        "${basename}-test.*"
    )
    
    # Search for test files
    for pattern in "${patterns[@]}"; do
        # Look in same directory
        local found=$(find "$dirname" -maxdepth 1 -name "$pattern" 2>/dev/null)
        if [ -n "$found" ]; then
            tests+=($found)
        fi
        
        # Look in test directories
        for test_dir in "test" "tests" "__tests__" "spec" "specs"; do
            if [ -d "$dirname/$test_dir" ]; then
                found=$(find "$dirname/$test_dir" -name "$pattern" 2>/dev/null)
                if [ -n "$found" ]; then
                    tests+=($found)
                fi
            fi
            
            # Check parent directory test folders
            if [ -d "$(dirname "$dirname")/$test_dir" ]; then
                found=$(find "$(dirname "$dirname")/$test_dir" -name "$pattern" 2>/dev/null)
                if [ -n "$found" ]; then
                    tests+=($found)
                fi
            fi
        done
    done
    
    # Return unique tests
    printf '%s\n' "${tests[@]}" | sort -u
}

# Function to analyze import dependencies
find_dependent_files() {
    local file="$1"
    local extension="${file##*.}"
    local basename=$(basename "$file" | sed 's/\.[^.]*$//')
    local dependents=()
    
    echo -e "${COLOR_CTO}  🏗️ Analyzing dependencies for $(basename "$file")${COLOR_RESET}"
    
    case "$extension" in
        py)
            # Python: Find files that import this module
            local module_name=$(echo "$file" | sed 's/\.py$//' | sed 's/\//./g' | sed 's/^\.\///')
            dependents=$(grep -r "from.*$basename import\|import.*$basename" --include="*.py" . 2>/dev/null | cut -d: -f1 | sort -u)
            ;;
            
        js|jsx|ts|tsx)
            # JavaScript/TypeScript: Find files that import this module
            local import_patterns=(
                "from ['\"].*$basename['\"]"
                "require\(['\"].*$basename['\"]\)"
                "import.*['\"].*$basename['\"]"
            )
            for pattern in "${import_patterns[@]}"; do
                found=$(grep -r "$pattern" --include="*.js" --include="*.jsx" --include="*.ts" --include="*.tsx" . 2>/dev/null | cut -d: -f1)
                if [ -n "$found" ]; then
                    dependents+=($found)
                fi
            done
            ;;
            
        go)
            # Go: Find files that import this package
            local package_path=$(dirname "$file")
            dependents=$(grep -r "import.*\".*$package_path\"" --include="*.go" . 2>/dev/null | cut -d: -f1 | sort -u)
            ;;
            
        java)
            # Java: Find files that import this class
            local class_name=$(basename "$file" .java)
            dependents=$(grep -r "import.*$class_name" --include="*.java" . 2>/dev/null | cut -d: -f1 | sort -u)
            ;;
    esac
    
    echo "$dependents"
}

# Function to run tests for JavaScript/TypeScript
run_javascript_tests() {
    local test_files=("$@")
    local result=0
    
    echo -e "${COLOR_QA}[QA-TESTING] 🧪 Running JavaScript/TypeScript tests${COLOR_RESET}"
    
    # Determine test runner
    local test_runner=""
    if [ -f "package.json" ]; then
        if grep -q "\"jest\"" package.json; then
            test_runner="jest"
        elif grep -q "\"mocha\"" package.json; then
            test_runner="mocha"
        elif grep -q "\"vitest\"" package.json; then
            test_runner="vitest"
        elif grep -q "\"test\":" package.json; then
            # Use npm test as fallback
            test_runner="npm"
        fi
    fi
    
    case "$test_runner" in
        jest)
            for test in "${test_files[@]}"; do
                echo -e "${COLOR_QA}  🧪 Jest: $(basename "$test")${COLOR_RESET}"
                npx jest "$test" --no-coverage 2>&1 | tee -a "$TEST_RESULTS"
                [ ${PIPESTATUS[0]} -ne 0 ] && result=1
            done
            ;;
        mocha)
            for test in "${test_files[@]}"; do
                echo -e "${COLOR_QA}  🧪 Mocha: $(basename "$test")${COLOR_RESET}"
                npx mocha "$test" 2>&1 | tee -a "$TEST_RESULTS"
                [ ${PIPESTATUS[0]} -ne 0 ] && result=1
            done
            ;;
        vitest)
            for test in "${test_files[@]}"; do
                echo -e "${COLOR_QA}  🧪 Vitest: $(basename "$test")${COLOR_RESET}"
                npx vitest run "$test" 2>&1 | tee -a "$TEST_RESULTS"
                [ ${PIPESTATUS[0]} -ne 0 ] && result=1
            done
            ;;
        npm)
            echo -e "${COLOR_QA}  🧪 Running npm test for affected files${COLOR_RESET}"
            npm test 2>&1 | tee -a "$TEST_RESULTS"
            result=${PIPESTATUS[0]}
            ;;
        *)
            echo -e "${COLOR_OPTIMIZE}  ℹ️ No test runner configured${COLOR_RESET}"
            ;;
    esac
    
    return $result
}

# Function to run tests for Python
run_python_tests() {
    local test_files=("$@")
    local result=0
    
    echo -e "${COLOR_QA}[QA-TESTING] 🧪 Running Python tests${COLOR_RESET}"
    
    if command -v pytest &> /dev/null; then
        for test in "${test_files[@]}"; do
            echo -e "${COLOR_QA}  🧪 Pytest: $(basename "$test")${COLOR_RESET}"
            pytest "$test" -v --tb=short 2>&1 | tee -a "$TEST_RESULTS"
            [ ${PIPESTATUS[0]} -ne 0 ] && result=1
        done
    elif command -v python &> /dev/null; then
        for test in "${test_files[@]}"; do
            echo -e "${COLOR_QA}  🧪 Unittest: $(basename "$test")${COLOR_RESET}"
            python -m unittest "$test" 2>&1 | tee -a "$TEST_RESULTS"
            [ ${PIPESTATUS[0]} -ne 0 ] && result=1
        done
    else
        echo -e "${COLOR_OPTIMIZE}  ℹ️ No Python test runner found${COLOR_RESET}"
    fi
    
    return $result
}

# Function to run tests for Go
run_go_tests() {
    local test_dir=$(dirname "$1")
    
    echo -e "${COLOR_QA}[QA-TESTING] 🧪 Running Go tests${COLOR_RESET}"
    
    cd "$test_dir"
    go test -v 2>&1 | tee -a "$TEST_RESULTS"
    return ${PIPESTATUS[0]}
}

# Main function to run affected tests
run_affected_tests() {
    local source_file="$1"
    local extension="${source_file##*.}"
    
    # Check if affected testing is enabled
    if [ -f "$CONFIG_FILE" ]; then
        enabled=$(grep '"affected_tests"' "$CONFIG_FILE" | grep -o 'true\|false')
        if [ "$enabled" == "false" ]; then
            return 0
        fi
    fi
    
    echo -e "${COLOR_WORKFLOW}[WORKFLOW-ORCHESTRATOR] 🎯 Finding affected tests${COLOR_RESET}"
    
    # Find directly related test files
    local test_files=$(find_related_tests "$source_file")
    
    # Find dependent files and their tests
    local dependent_files=$(find_dependent_files "$source_file")
    for dep in $dependent_files; do
        local dep_tests=$(find_related_tests "$dep")
        if [ -n "$dep_tests" ]; then
            test_files="$test_files\n$dep_tests"
        fi
    done
    
    # Deduplicate test files
    test_files=$(echo -e "$test_files" | sort -u | grep -v "^$")
    
    if [ -z "$test_files" ]; then
        echo -e "${COLOR_QA}  ℹ️ No related tests found${COLOR_RESET}"
        return 0
    fi
    
    # Convert to array
    IFS=$'\n' read -rd '' -a test_array <<<"$test_files"
    
    echo -e "${COLOR_QA}  📊 Found ${#test_array[@]} affected test file(s)${COLOR_RESET}"
    
    # Save affected tests for reference
    echo "$test_files" > "$AFFECTED_TESTS"
    
    # Run tests based on file type
    local result=0
    case "$extension" in
        js|jsx|ts|tsx)
            run_javascript_tests "${test_array[@]}"
            result=$?
            ;;
        py)
            run_python_tests "${test_array[@]}"
            result=$?
            ;;
        go)
            run_go_tests "${test_array[@]}"
            result=$?
            ;;
        *)
            echo -e "${COLOR_QA}  ℹ️ No test runner for .$extension files${COLOR_RESET}"
            ;;
    esac
    
    # Report results
    if [ $result -eq 0 ]; then
        echo -e "${COLOR_QA}  ✅ All affected tests passed${COLOR_RESET}"
    else
        echo -e "${COLOR_SECURITY}  ❌ Some tests failed${COLOR_RESET}"
        echo -e "${COLOR_BUG}[BUG-TRIAGE] 🐛 Test failures detected - consider bug triage${COLOR_RESET}"
        
        # Save failed tests for analysis
        echo "FAILED_TESTS: $(date)" >> "$TEST_RESULTS"
        cat "$AFFECTED_TESTS" >> "$TEST_RESULTS"
    fi
    
    return $result
}

# Function to run all tests in watch mode
run_test_watch() {
    echo -e "${COLOR_QA}[QA-TESTING] 🧪 Starting test watch mode${COLOR_RESET}"
    
    if [ -f "package.json" ]; then
        if grep -q "\"jest\"" package.json; then
            npx jest --watch
        elif grep -q "\"vitest\"" package.json; then
            npx vitest
        else
            echo -e "${COLOR_OPTIMIZE}  ℹ️ No watch mode available${COLOR_RESET}"
        fi
    fi
}

# Main execution
file_path="$1"
operation="$2"

case "$operation" in
    "watch")
        run_test_watch
        ;;
    "all")
        echo -e "${COLOR_QA}[QA-TESTING] 🧪 Running all tests${COLOR_RESET}"
        if [ -f "package.json" ]; then
            npm test
        elif command -v pytest &> /dev/null; then
            pytest
        fi
        ;;
    *)
        if [ -f "$file_path" ]; then
            run_affected_tests "$file_path"
        fi
        ;;
esac