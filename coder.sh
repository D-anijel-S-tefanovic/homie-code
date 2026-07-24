#!/usr/bin/env bash

# 1. CONFIGURATION
# Using qwen2.5-coder for best-in-class coding performance
MODEL="qwen2.5-coder:3b"
# Ensure the logs directory exists before setting the log file path
mkdir -p logs
LOG_FILE="logs/code_review_$(date +%Y%m%d_%H%M%S).log"

# Use a function for help/usage
usage() {
    echo "Usage: $(basename "$0") <file1> <file2> <file3> ..." >&2
    exit 1
}

# 2. INPUT VALIDATION
# Ensure user provided a valid path(s) exit early to avoid downstream failures
# Check if at least one argument is provided
[[ $# -eq 0 ]] && usage

# 3. OLLAMA VALIDATION STEPS:
# Ensure ollama is installed
if ! command -v ollama &> /dev/null; then
    echo "❌ Error: ollama is not installed or not in PATH."
    exit 1
fi
# Check if model exists locally to avoid a slow pull
if ! ollama list | grep -q "$MODEL"; then
    echo "⚠️ Warning: $MODEL not found locally. Pulling now..."
    ollama pull "$MODEL"
fi

# 4. ARCHITECTURAL ANALYSIS PIPELINE
# Notify the user that the analysis has begun (feedback loop)
echo "🔍 Analyzing $# file(s)..."

# Stream the file content into the model using a Here-Document (stdin).
# Wrap all generation logic in a block to pipe everything into Ollama at once.
# We also tee the output to a log file so you have a persistent record.
{
    echo "# --- System Prompt ---"
    echo "You are a Senior Software Engineer specializing in Application Development, Data Engineering, and Cloud Infrastructure."
    echo "Analyze the provided code files. Provide a concise, technical review focusing on:"
    echo "1. Logic Review: Edge cases and performance bottlenecks."
    echo "2. Refactoring: More idiomatic or efficient patterns."
    echo "3. Security/Scalability: Cloud-native best practices."
    echo "Do not include fluff. Be actionable."
    echo -e "\n--- Contextual Input ---\n"

    for file in "$@"; do
        if [[ -f "$file" ]]; then
            echo -e "\n=== FILE: $file ===\n"
            cat "$file"
        else
            echo "⚠️ Warning: '$file' not found, skipping." >&2
        fi
    done
    echo -e "\n--- End of files. Please provide your review now. ---"

} | ollama run "$MODEL" | tee "$LOG_FILE"

echo -e "\n✅ Review complete. Full output saved to: $LOG_FILE"
