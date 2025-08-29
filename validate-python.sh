#!/bin/bash
# Hook for validating Python files before writing/editing

file_path="$1"

# Only process Python files
if [[ "$file_path" == *.py ]]; then
    echo "🐍 Validating Python syntax for: $(basename "$file_path")"
    
    # Check if file exists and validate syntax
    if [ -f "$file_path" ]; then
        python3 -m py_compile "$file_path" 2>/dev/null
        if [ $? -eq 0 ]; then
            echo "✅ Python syntax valid"
        else
            echo "⚠️ Python syntax check failed - proceed with caution"
        fi
    fi
fi