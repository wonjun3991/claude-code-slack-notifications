#!/bin/bash

# Claude Code Slack Notification Script
# Sends notifications to Slack when Claude Code completes tasks

STOP_REASON="$1"
TRANSCRIPT="$2"

# Check if SLACK_WEBHOOK_URL is set
if [ -z "$SLACK_WEBHOOK_URL" ]; then
  echo "Error: SLACK_WEBHOOK_URL environment variable is not set" >&2
  echo "Please set it in your shell configuration file (~/.zshrc or ~/.bashrc)" >&2
  exit 1
fi

# Get project information
PROJECT_DIR="${CLAUDE_WORKING_DIRECTORY:-$(pwd)}"
PROJECT_NAME="${CLAUDE_PROJECT_NAME:-$(basename "$PROJECT_DIR")}"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# Truncate and escape transcript for JSON
# Limit to 1000 characters to avoid overly long messages
TRUNCATED_TRANSCRIPT=$(echo "$TRANSCRIPT" | head -c 1000)
if [ ${#TRANSCRIPT} -gt 1000 ]; then
  TRUNCATED_TRANSCRIPT="${TRUNCATED_TRANSCRIPT}..."
fi

# Escape special characters for JSON
ESCAPED_TRANSCRIPT=$(echo "$TRUNCATED_TRANSCRIPT" | \
  sed 's/\\/\\\\/g' | \
  sed 's/"/\\"/g' | \
  sed ':a;N;$!ba;s/\n/\\n/g' | \
  sed 's/\t/\\t/g')

# Determine emoji based on stop reason
case "$STOP_REASON" in
  "completed"|"success")
    EMOJI="✅"
    COLOR="#36a64f"  # green
    ;;
  "error"|"failed")
    EMOJI="❌"
    COLOR="#ff0000"  # red
    ;;
  "user_interrupted"|"interrupted")
    EMOJI="⏸️"
    COLOR="#ffa500"  # orange
    ;;
  "timeout")
    EMOJI="⏱️"
    COLOR="#ff8c00"  # dark orange
    ;;
  *)
    EMOJI="🤖"
    COLOR="#439FE0"  # blue
    ;;
esac

# Create Slack message with blocks for better formatting
# Using Slack's Block Kit for rich formatting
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
          "text": "*Directory:*\\n\`${PROJECT_DIR}\`"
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

# Extract status code from response
HTTP_CODE=$(echo "$HTTP_RESPONSE" | tail -n1)
RESPONSE_BODY=$(echo "$HTTP_RESPONSE" | sed '$d')

# Check if the request was successful
if [ "$HTTP_CODE" = "200" ]; then
  echo "Slack notification sent successfully"
  exit 0
else
  echo "Error sending Slack notification. HTTP status code: $HTTP_CODE" >&2
  echo "Response: $RESPONSE_BODY" >&2
  exit 1
fi
