#!/bin/bash
# Context7 MCP Integration Hook

# Source colors
source /Users/bryansparks/.claude/subagent-colors.sh

# Function to fetch documentation
fetch_docs() {
    local library="$1"
    local topic="$2"
    
    echo -e "${COLOR_DOCS}📚 [CONTEXT7] Fetching Documentation${COLOR_RESET}"
    echo "  Library: $library"
    
    if [ -n "$topic" ]; then
        echo "  Topic: $topic"
    fi
    
    echo ""
    echo "Operations:"
    echo "  • Resolving library ID"
    echo "  • Fetching latest documentation"
    echo "  • Getting code examples"
    echo "  • Injecting into context"
}

# Function to check if Context7 is needed
needs_context7() {
    local task="$1"
    
    # Keywords that suggest documentation needs
    if echo "$task" | grep -qiE "use context7|documentation|api reference|how to use|library|framework"; then
        return 0
    fi
    
    # Specific library mentions
    if echo "$task" | grep -qiE "react|vue|angular|express|django|fastapi|tensorflow|pytorch"; then
        return 0
    fi
    
    return 1
}

# Function for common library lookups
quick_lookup() {
    local library="$1"
    
    echo -e "${COLOR_DOCS}[CONTEXT7] Quick Documentation Lookup${COLOR_RESET}"
    
    case "$library" in
        "react")
            echo "  📖 React Documentation"
            echo "  • Latest hooks API"
            echo "  • Component patterns"
            echo "  • Best practices"
            ;;
        "node")
            echo "  📖 Node.js Documentation"
            echo "  • Built-in modules"
            echo "  • API references"
            echo "  • Version-specific features"
            ;;
        "python")
            echo "  📖 Python Documentation"
            echo "  • Standard library"
            echo "  • Package documentation"
            echo "  • Code examples"
            ;;
        *)
            echo "  📖 $library Documentation"
            echo "  • API reference"
            echo "  • Code examples"
            echo "  • Best practices"
            ;;
    esac
}

# Main execution
case "$1" in
    fetch)
        fetch_docs "$2" "$3"
        ;;
    check)
        needs_context7 "$2"
        ;;
    lookup)
        quick_lookup "$2"
        ;;
    *)
        echo "Usage: $0 {fetch|check|lookup} [args...]"
        echo ""
        echo "Examples:"
        echo "  $0 fetch react hooks"
        echo "  $0 check 'how to use express middleware'"
        echo "  $0 lookup python"
        ;;
esac
