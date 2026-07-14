#!/bin/bash

# 1. CONFIGURATION
# Using qwen2.5-coder for best-in-class coding performance
MODEL="qwen2.5-coder:7b"
INPUT_FILE=$1 # Pass the filename as the first argument

# 2. INPUT VALIDATION
# Ensure user provided a valid path; exit early to avoid downstream failures
if [ -z "$INPUT_FILE" ] || [ ! -f "$INPUT_FILE" ]; then
    echo "Usage: ./coder.sh <file_to_analyze>"
    exit 1
fi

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
echo "🔍 Analyzing $INPUT_FILE for architectural improvements..."

# Stream the file content into the model using a Here-Document (stdin).
# This avoids shell-variable quoting issues and prevents command-line
# buffer overflow with large files.
cat <<EOF | ollama run "$MODEL"
# --- System Prompt ---
# Define Persona and operational constraints to ensure high-signal,
# actionable, and professional-grade engineering output.
You are a Senior Software Engineer specializing in Application Development, Data Engineering, and Cloud Infrastructure.

Analyze the provided code/log/architecture file. Provide a concise, technical review focusing on:
1. Logic Review: Edge cases and performance bottlenecks.
2. Refactoring: More idiomatic or efficient patterns.
3. Security/Scalability: Cloud-native best practices.

Do not include fluff. Be actionable.

---
# --- Contextual Input ---
FILE_CONTENT:
$(cat "$INPUT_FILE")
---
EOF
