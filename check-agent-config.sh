#!/bin/bash
# Hook to check for agent configuration files when working on agent code

file_path="$1"

# Check if working on agent-related files
if [[ "$file_path" == *agent* ]] || [[ "$file_path" == *mcp* ]]; then
    echo "🤖 Agent/MCP file detected: $(basename "$file_path")"
    
    # Look for configuration files
    if [[ "$file_path" == *.py ]]; then
        # Check for LangGraph configuration
        if grep -q "from langgraph" "$file_path" 2>/dev/null; then
            echo "📊 LangGraph agent detected"
        fi
        
        # Check for MCP imports
        if grep -q "import mcp" "$file_path" 2>/dev/null || grep -q "from mcp" "$file_path" 2>/dev/null; then
            echo "🔌 MCP integration detected"
        fi
    fi
    
    if [[ "$file_path" == *.ts ]] || [[ "$file_path" == *.tsx ]]; then
        # Check for MCP server code
        if grep -q "@modelcontextprotocol" "$file_path" 2>/dev/null; then
            echo "📡 MCP server code detected"
        fi
    fi
fi