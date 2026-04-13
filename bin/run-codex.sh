#!/bin/bash
# deep-reading Codex executor wrapper
#
# Delegates paper deep-reading to Codex (GPT-5.4) instead of running in Claude Code.
# Use this when you want to save Claude Code tokens — Codex has unlimited quota.
#
# Usage:
#   run-codex.sh <paper-source> [options]
#
# Arguments:
#   paper-source     Required. PDF path, DOI URL, arXiv URL, or "paste" for pasted text
#
# Options:
#   --mode logic|question     Default: logic
#   --output PATH             Default: ~/Desktop/deep_reading_[timestamp].html
#   --questions "Q1;Q2;Q3"    Mode A only, max 8 questions semicolon-separated
#   --course "Course Name"    Optional course/seminar name for header
#   --depth full|essential    Default: full
#   --background              Run Codex in background, print PID and exit
#   --help                    Show this help

set -euo pipefail

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUNNER_PROMPT="${SKILL_DIR}/CODEX_RUNNER.md"
CODEX_BIN="${HOME}/.npm-global/bin/codex"

if [ ! -f "$RUNNER_PROMPT" ]; then
  echo "ERROR: Runner prompt not found at $RUNNER_PROMPT" >&2
  exit 1
fi
if [ ! -x "$CODEX_BIN" ]; then
  echo "ERROR: Codex CLI not found at $CODEX_BIN" >&2
  exit 1
fi

MODE="logic"
OUTPUT=""
QUESTIONS=""
COURSE=""
DEPTH="full"
BACKGROUND=0
PAPER=""

print_help() {
  sed -n '2,22p' "$0" | sed 's/^# \{0,1\}//'
  exit 0
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --help|-h) print_help ;;
    --mode) MODE="$2"; shift 2 ;;
    --output) OUTPUT="$2"; shift 2 ;;
    --questions) QUESTIONS="$2"; shift 2 ;;
    --course) COURSE="$2"; shift 2 ;;
    --depth) DEPTH="$2"; shift 2 ;;
    --background) BACKGROUND=1; shift ;;
    -*) echo "ERROR: Unknown option: $1" >&2; exit 1 ;;
    *)
      if [ -z "$PAPER" ]; then
        PAPER="$1"
      else
        echo "ERROR: Multiple paper sources given. Quote paths with spaces." >&2
        exit 1
      fi
      shift
      ;;
  esac
done

if [ -z "$PAPER" ]; then
  echo "ERROR: No paper source specified. Run with --help for usage." >&2
  exit 1
fi

if [ "$MODE" != "logic" ] && [ "$MODE" != "question" ]; then
  echo "ERROR: --mode must be 'logic' or 'question', got: $MODE" >&2
  exit 1
fi
if [ "$MODE" = "question" ] && [ -z "$QUESTIONS" ]; then
  echo "ERROR: --mode question requires --questions 'Q1;Q2;...'" >&2
  exit 1
fi

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
if [ -z "$OUTPUT" ]; then
  OUTPUT="${HOME}/Desktop/deep_reading_${TIMESTAMP}.html"
fi

# Persistent working dir for prompt file. Foreground mode cleans up on exit;
# background mode must NOT clean up because the nohup'd process still needs the file.
WORKDIR="${HOME}/.claude/skills/deep-reading/.runs/${TIMESTAMP}"
mkdir -p "$WORKDIR"
COMBINED_PROMPT="${WORKDIR}/prompt.md"
CODEX_OUTPUT="${WORKDIR}/codex_output.md"

# Only trap cleanup in foreground mode
if [ "$BACKGROUND" = "0" ]; then
  trap 'rm -rf "$WORKDIR"' EXIT
fi

sed "s|/Users/xujiabing/.claude/skills/deep-reading|${SKILL_DIR}|g" "$RUNNER_PROMPT" > "$COMBINED_PROMPT"
cat >> "$COMBINED_PROMPT" <<TASK_EOF

### Task instance

- **Paper source**: $PAPER
- **Mode**: $MODE
- **Depth**: $DEPTH
- **Output path**: $OUTPUT
TASK_EOF

if [ -n "$QUESTIONS" ]; then
  echo "- **Questions**: $QUESTIONS" >> "$COMBINED_PROMPT"
fi
if [ -n "$COURSE" ]; then
  echo "- **Course**: $COURSE" >> "$COMBINED_PROMPT"
fi

cat >> "$COMBINED_PROMPT" <<'END_TASK'

Proceed. Read the 3 spec files first, then process the paper according to the workflow. Write the final HTML to the output path above. Return the completion report when done.
END_TASK

echo "=== Deep-Reading Codex Executor ==="
echo "Paper:  $PAPER"
echo "Mode:   $MODE"
echo "Depth:  $DEPTH"
echo "Output: $OUTPUT"
[ -n "$QUESTIONS" ] && echo "Questions: $QUESTIONS"
[ -n "$COURSE" ] && echo "Course: $COURSE"
echo "Prompt: $(wc -l < "$COMBINED_PROMPT") lines at $COMBINED_PROMPT"
echo "===================================="

if [ "$BACKGROUND" = "1" ]; then
  LOG_FILE="${HOME}/Desktop/deep_reading_codex_${TIMESTAMP}.log"
  # Use nohup + disown to fully detach. Keep WORKDIR intact so the nohup'd process
  # can still find $COMBINED_PROMPT after this wrapper script exits.
  nohup bash -c "cat '$COMBINED_PROMPT' | '$CODEX_BIN' exec --dangerously-bypass-approvals-and-sandbox --ephemeral" > "$LOG_FILE" 2>&1 &
  PID=$!
  disown "$PID" 2>/dev/null || true
  echo "✅ Codex launched in background (PID: $PID)"
  echo "📋 Log: $LOG_FILE"
  echo "📁 Workdir: $WORKDIR (preserved until you manually clean)"
  echo "⏱  Typical runtime: 3-10 minutes per paper"
  echo ""
  echo "Check progress:"
  echo "  tail -f '$LOG_FILE'"
  echo ""
  echo "When done, open the HTML:"
  echo "  open '$OUTPUT'"
else
  cat "$COMBINED_PROMPT" | "$CODEX_BIN" exec --dangerously-bypass-approvals-and-sandbox --ephemeral -o "$CODEX_OUTPUT"
  echo ""
  echo "=== Codex output ==="
  cat "$CODEX_OUTPUT"
  echo ""
  if [ -f "$OUTPUT" ]; then
    echo "✅ HTML written: $OUTPUT"
    echo "   Size: $(wc -c < "$OUTPUT") bytes, $(wc -l < "$OUTPUT") lines"
  else
    echo "⚠️  Expected output file not found: $OUTPUT"
    echo "    Check the Codex output above for errors."
  fi
fi
