#!/bin/bash
# Hook to detect feature completion and trigger tests

# Function to detect feature completion patterns
detect_feature_completion() {
    local file_path="$1"
    local file_content="$2"
    
    # Check for feature completion indicators
    if [[ "$file_content" == *"// FEATURE_COMPLETE"* ]] || \
       [[ "$file_content" == *"# FEATURE_COMPLETE"* ]] || \
       [[ "$file_content" == *"TODO: Feature complete"* ]] || \
       [[ "$file_content" == *"feat:"* && "$file_content" == *"complete"* ]]; then
        return 0
    fi
    
    # Check if this is a feature branch merge
    if [[ "$file_path" == *"feat/"* ]] || [[ "$file_path" == *"feature/"* ]]; then
        return 0
    fi
    
    return 1
}

# Function to trigger comprehensive testing
trigger_tests() {
    echo "🎯 Feature completion detected! Triggering comprehensive test suite..."
    
    # Create test results directory
    mkdir -p "$HOME/.claude/test-results"
    timestamp=$(date +%Y%m%d_%H%M%S)
    
    # Trigger different test suites based on project type
    if [ -f "package.json" ]; then
        echo "📦 Running JavaScript/TypeScript tests..."
        npm test > "$HOME/.claude/test-results/npm-test-$timestamp.log" 2>&1 &
    fi
    
    if [ -f "requirements.txt" ] || [ -f "pyproject.toml" ]; then
        echo "🐍 Running Python tests..."
        python -m pytest > "$HOME/.claude/test-results/pytest-$timestamp.log" 2>&1 &
    fi
    
    echo "✅ Tests initiated. Check ~/.claude/test-results/ for results"
}

# Main execution
file_path="$1"
file_content="$2"

if detect_feature_completion "$file_path" "$file_content"; then
    trigger_tests
fi