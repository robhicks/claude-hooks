#!/bin/bash
# Comprehensive test runner for feature completion

echo "🚀 Starting comprehensive test suite..."

# Configuration
TEST_RESULTS_DIR="$HOME/.claude/test-results"
PROJECT_ROOT="$(pwd)"
timestamp=$(date +%Y%m%d_%H%M%S)
REPORT_FILE="$TEST_RESULTS_DIR/test-report-$timestamp.md"

# Create results directory
mkdir -p "$TEST_RESULTS_DIR"

# Initialize report
cat > "$REPORT_FILE" << EOF
# Test Report - $(date)
Project: $PROJECT_ROOT

## Test Results Summary

EOF

# Function to run tests and capture results
run_test_suite() {
    local suite_name="$1"
    local command="$2"
    local log_file="$TEST_RESULTS_DIR/${suite_name}-$timestamp.log"
    
    echo "Running $suite_name..."
    echo "### $suite_name" >> "$REPORT_FILE"
    
    if eval "$command" > "$log_file" 2>&1; then
        echo "✅ $suite_name: PASSED"
        echo "✅ **Status**: PASSED" >> "$REPORT_FILE"
    else
        echo "❌ $suite_name: FAILED"
        echo "❌ **Status**: FAILED" >> "$REPORT_FILE"
        echo "See log: $log_file" >> "$REPORT_FILE"
    fi
    echo "" >> "$REPORT_FILE"
}

# Detect and run appropriate test suites
echo "## Running Test Suites" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# JavaScript/TypeScript tests
if [ -f "package.json" ]; then
    # Unit tests
    if grep -q '"test"' package.json; then
        run_test_suite "JavaScript/TypeScript Unit Tests" "npm test"
    fi
    
    # Linting
    if grep -q '"lint"' package.json; then
        run_test_suite "JavaScript/TypeScript Linting" "npm run lint"
    fi
    
    # Type checking
    if grep -q '"typecheck"' package.json || grep -q '"type-check"' package.json; then
        run_test_suite "TypeScript Type Checking" "npm run typecheck || npm run type-check"
    fi
    
    # E2E tests
    if grep -q '"e2e"' package.json; then
        run_test_suite "E2E Tests" "npm run e2e"
    fi
fi

# Python tests
if [ -f "requirements.txt" ] || [ -f "pyproject.toml" ] || [ -f "setup.py" ]; then
    # Unit tests
    if command -v pytest &> /dev/null; then
        run_test_suite "Python Unit Tests" "python -m pytest -v"
    elif command -v python -m unittest &> /dev/null; then
        run_test_suite "Python Unit Tests" "python -m unittest discover"
    fi
    
    # Type checking
    if command -v mypy &> /dev/null; then
        run_test_suite "Python Type Checking" "mypy ."
    fi
    
    # Linting
    if command -v ruff &> /dev/null; then
        run_test_suite "Python Linting (Ruff)" "ruff check ."
    elif command -v flake8 &> /dev/null; then
        run_test_suite "Python Linting (Flake8)" "flake8 ."
    fi
    
    # Formatting check
    if command -v black &> /dev/null; then
        run_test_suite "Python Formatting" "black --check ."
    fi
fi

# Docker tests
if [ -f "docker-compose.yml" ] || [ -f "docker-compose.yaml" ]; then
    run_test_suite "Docker Compose Validation" "docker-compose config -q"
fi

# Security scanning
if command -v npm &> /dev/null && [ -f "package-lock.json" ]; then
    run_test_suite "NPM Security Audit" "npm audit --audit-level=moderate"
fi

if command -v safety &> /dev/null && [ -f "requirements.txt" ]; then
    run_test_suite "Python Security Check" "safety check"
fi

# Performance benchmarks (if available)
if [ -f "benchmarks" ] || [ -d "benchmarks" ]; then
    echo "### Performance Benchmarks" >> "$REPORT_FILE"
    echo "⏱️ Benchmark tests detected but not auto-run (manual intervention required)" >> "$REPORT_FILE"
    echo "" >> "$REPORT_FILE"
fi

# Generate summary
echo "" >> "$REPORT_FILE"
echo "## Summary" >> "$REPORT_FILE"
echo "Test report generated at: $REPORT_FILE" >> "$REPORT_FILE"
echo "Detailed logs available in: $TEST_RESULTS_DIR" >> "$REPORT_FILE"

# Display summary
echo ""
echo "📊 Test suite completed!"
echo "📄 Report: $REPORT_FILE"
echo "📁 Logs: $TEST_RESULTS_DIR"

# Return overall status
if grep -q "❌" "$REPORT_FILE"; then
    echo "⚠️ Some tests failed. Review the report for details."
    exit 1
else
    echo "✅ All tests passed!"
    exit 0
fi