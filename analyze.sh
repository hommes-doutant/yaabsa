#!/bin/bash

clip() {
  local input
  input=$(cat)
  local b64=$(printf %s "$input" | base64 -w 0 2>/dev/null || printf %s "$input" | base64)
  local osc52_sequence_output=$(printf "\033]52;c;%s\007" "$b64")
  printf "%s" "$osc52_sequence_output" > /dev/tty 2>/dev/null || printf "%s" "$osc52_sequence_output" >&2
}

# ANSI escape codes for colors
RED='\033[0;31m'
YELLOW='\033[0;33m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

# Run dart analyze and capture output
ANALYZE_OUTPUT=$(fvm dart analyze 2>&1)
EXIT_CODE=$?

# Count error lines (lines containing "error" or "Error", case-insensitive)
ERROR_COUNT=$(echo "$ANALYZE_OUTPUT" | grep -c -i "error -" 2>/dev/null)
WARNING_COUNT=$(echo "$ANALYZE_OUTPUT" | grep -c -i "warning -" 2>/dev/null)
INFO_COUNT=$(echo "$ANALYZE_OUTPUT" | grep -c -i "info -" 2>/dev/null)

# Determine color based on error count
if [ "$ERROR_COUNT" -gt 0 ]; then
    SUMMARY_COLOR=$RED
elif [ "$WARNING_COUNT" -gt 0 ]; then
    SUMMARY_COLOR=$YELLOW
else
    SUMMARY_COLOR=$GREEN
fi

# Create summary for clipboard
SUMMARY="Dart Analysis Results:
Errors: $ERROR_COUNT
Warnings: $WARNING_COUNT
Exit Code: $EXIT_CODE

Full Output:
$ANALYZE_OUTPUT"

# For terminal output (short version) with color
TERMINAL_OUTPUT="Dart Analysis Complete!
Errors: $ERROR_COUNT
Warnings: $WARNING_COUNT
Exit Code: $EXIT_CODE"

# Send summary to special marker for clipboard extraction
echo "$SUMMARY" | clip

# Output short version to terminal with color
echo ""
echo -e "Dart Analysis Complete!"
echo ""
echo -e "\033[0;33mErrors: $ERROR_COUNT\033[0m"
echo -e "Warnings: $WARNING_COUNT"
echo -e "Infos: $INFO_COUNT"
echo ""
echo -e "\033[0;32mExit Code: $EXIT_CODE\033[0m"
# Exit with original dart analyze exit code
exit $EXIT_CODE