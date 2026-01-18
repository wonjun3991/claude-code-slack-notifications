#!/bin/bash

# Custom Claude Code Slack Notification Script
# This is an example of how you can customize the notification script

STOP_REASON="$1"
TRANSCRIPT="$2"

# Check if SLACK_WEBHOOK_URL is set
if [ -z "$SLACK_WEBHOOK_URL" ]; then
  echo "Error: SLACK_WEBHOOK_URL environment variable is not set" >&2
  exit 1
fi

# Get project information
PROJECT_DIR="${CLAUDE_WORKING_DIRECTORY:-$(pwd)}"
PROJECT_NAME="${CLAUDE_PROJECT_NAME:-$(basename "$PROJECT_DIR")}"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
USER="${USER:-$(whoami)}"
HOSTNAME=$(hostname)

# Git information (if in a git repository)
GIT_BRANCH=""
GIT_COMMIT=""
if git rev-parse --git-dir > /dev/null 2>&1; then
  GIT_BRANCH=$(git branch --show-current 2>/dev/null || echo "unknown")
  GIT_COMMIT=$(git rev-parse --short HEAD 2>/dev/null || echo "unknown")
fi

# Truncate and escape transcript
TRUNCATED_TRANSCRIPT=$(echo "$TRANSCRIPT" | head -c 500)
if [ ${#TRANSCRIPT} -gt 500 ]; then
  TRUNCATED_TRANSCRIPT="${TRUNCATED_TRANSCRIPT}..."
fi

ESCAPED_TRANSCRIPT=$(echo "$TRUNCATED_TRANSCRIPT" | \
  sed 's/\\/\\\\/g' | \
  sed 's/"/\\"/g' | \
  sed ':a;N;$!ba;s/\n/\\n/g' | \
  sed 's/\t/\\t/g')

# Determine emoji and color
case "$STOP_REASON" in
  "completed"|"success")
    EMOJI="✅"
    COLOR="#36a64f"
    ;;
  "error"|"failed")
    EMOJI="❌"
    COLOR="#ff0000"
    ;;
  "user_interrupted"|"interrupted")
    EMOJI="⏸️"
    COLOR="#ffa500"
    ;;
  *)
    EMOJI="🤖"
    COLOR="#439FE0"
    ;;
esac

# Create enhanced Slack message with git info
GIT_INFO=""
if [ -n "$GIT_BRANCH" ]; then
  GIT_INFO=",
        {
          \"type\": \"mrkdwn\",
          \"text\": \"*Branch:*\\n\`${GIT_BRANCH}\`\"
        },
        {
          \"type\": \"mrkdwn\",
          \"text\": \"*Commit:*\\n\`${GIT_COMMIT}\`\"
        }"
fi

read -r -d '' PAYLOAD << EOF
{
  "text": "${EMOJI} Claude Code task ${STOP_REASON}",
  "blocks": [
    {
      "type": "header",
      "text": {
        "type": "plain_text",
        "text": "${EMOJI} Claude Code Task Completed"
      }
    },
    {
      "type": "section",
      "fields": [
        {
          "type": "mrkdwn",
          "text": "*Project:*\\n${PROJECT_NAME}"
        },
        {
          "type": "mrkdwn",
          "text": "*Status:*\\n${STOP_REASON}"
        },
        {
          "type": "mrkdwn",
          "text": "*Time:*\\n${TIMESTAMP}"
        },
        {
          "type": "mrkdwn",
          "text": "*User:*\\n${USER}@${HOSTNAME}"
        }${GIT_INFO}
      ]
    },
    {
      "type": "context",
      "elements": [
        {
          "type": "mrkdwn",
          "text": "📁 \`${PROJECT_DIR}\`"
        }
      ]
    },
    {
      "type": "divider"
    },
    {
      "type": "section",
      "text": {
        "type": "mrkdwn",
        "text": "*Summary:*\\n\`\`\`${ESCAPED_TRANSCRIPT}\`\`\`"
      }
    }
  ]
}
EOF

# Send to Slack
HTTP_RESPONSE=$(curl -s -w "\n%{http_code}" -X POST \
  -H 'Content-type: application/json' \
  --data "$PAYLOAD" \
  "$SLACK_WEBHOOK_URL")

HTTP_CODE=$(echo "$HTTP_RESPONSE" | tail -n1)

if [ "$HTTP_CODE" = "200" ]; then
  echo "Slack notification sent successfully"
  exit 0
else
  echo "Error sending Slack notification. HTTP status code: $HTTP_CODE" >&2
  exit 1
fi
