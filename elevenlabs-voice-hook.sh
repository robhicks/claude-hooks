#!/bin/bash
# elevenlabs-voice-hook.sh
# Voice feedback using ElevenLabs MCP server instead of macOS 'say'

# Configuration
ELEVENLABS_API_KEY="${ELEVENLABS_API_KEY}"
AUDIO_OUTPUT_DIR="$HOME/.claude/audio"
VOICE_ID="${ELEVENLABS_VOICE_ID:-21m00Tcm4TlvDq8ikWAM}"  # Default to Rachel voice
LOG_FILE="$HOME/.claude/elevenlabs-voice.log"

# Create audio directory if it doesn't exist
mkdir -p "$AUDIO_OUTPUT_DIR"

# Function to generate speech with ElevenLabs
generate_speech() {
    local text="$1"
    local output_file="$2"
    
    # If no output file specified, generate timestamp-based name
    if [ -z "$output_file" ]; then
        output_file="$AUDIO_OUTPUT_DIR/speech_$(date +%Y%m%d_%H%M%S).mp3"
    fi
    
    # Log the request
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Generating speech: $text" >> "$LOG_FILE"
    
    # Use Python to call ElevenLabs API
    python3 -c "
import os
import sys
from elevenlabs import generate, save

try:
    # Generate audio
    audio = generate(
        text='$text',
        voice='$VOICE_ID',
        api_key='$ELEVENLABS_API_KEY'
    )
    
    # Save audio file
    save(audio, '$output_file')
    print('$output_file')
    sys.exit(0)
except Exception as e:
    print(f'Error: {e}', file=sys.stderr)
    sys.exit(1)
" 2>> "$LOG_FILE"
    
    if [ $? -eq 0 ]; then
        echo "✅ Audio generated: $output_file" >> "$LOG_FILE"
        # Play the audio file on macOS
        if command -v afplay &> /dev/null; then
            afplay "$output_file" &
        fi
        return 0
    else
        echo "❌ Failed to generate audio" >> "$LOG_FILE"
        # Fallback to macOS 'say' command
        if command -v say &> /dev/null; then
            say "$text"
        fi
        return 1
    fi
}

# Function to speak text (replacement for 'say' command)
speak() {
    local text="$1"
    
    # Check if ElevenLabs API key is configured
    if [ -z "$ELEVENLABS_API_KEY" ]; then
        echo "⚠️  ElevenLabs API key not configured, falling back to 'say'" >> "$LOG_FILE"
        if command -v say &> /dev/null; then
            say "$text"
        else
            echo "$text"
        fi
        return
    fi
    
    # Generate and play speech
    generate_speech "$text"
}

# Function to announce events with voice
announce_event() {
    local event_type="$1"
    local details="$2"
    
    case "$event_type" in
        "session_start")
            speak "Claude Code session started"
            ;;
        "agent_engaged")
            speak "Engaging $details agent"
            ;;
        "task_complete")
            speak "Task completed"
            ;;
        "error")
            speak "Error: $details"
            ;;
        "test_run")
            speak "Running tests"
            ;;
        "build_complete")
            speak "Build completed successfully"
            ;;
        "deployment")
            speak "Deployment initiated"
            ;;
        *)
            speak "$details"
            ;;
    esac
}

# Main execution
if [ $# -eq 0 ]; then
    echo "Usage: $0 <event_type> [details]"
    echo "   or: $0 speak <text>"
    exit 1
fi

if [ "$1" = "speak" ]; then
    shift
    speak "$*"
else
    announce_event "$1" "$2"
fi