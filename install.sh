#!/bin/bash

# Claude Code Slack Notifications - Installation Script
# This script installs the notification hook globally for Claude Code

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="$HOME/.local/bin"
CLAUDE_CONFIG_DIR="$HOME/.claude"
CLAUDE_SETTINGS="$CLAUDE_CONFIG_DIR/settings.json"
SCRIPT_NAME="claude-slack-notify.sh"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "🚀 Claude Code Slack Notifications - Installation"
echo "=================================================="
echo ""

# Check if curl is installed
if ! command -v curl &> /dev/null; then
    echo -e "${RED}❌ Error: curl is not installed. Please install curl first.${NC}"
    exit 1
fi

# Check if jq is installed (optional but recommended)
if ! command -v jq &> /dev/null; then
    echo -e "${YELLOW}⚠️  Warning: jq is not installed. JSON manipulation will be limited.${NC}"
    echo -e "${YELLOW}   Install jq for better experience: brew install jq (macOS) or apt install jq (Linux)${NC}"
    echo ""
fi

# Create installation directory if it doesn't exist
echo "📁 Creating installation directory..."
mkdir -p "$INSTALL_DIR"

# Copy the notification script
echo "📋 Copying notification script..."
if [ -f "$SCRIPT_DIR/$SCRIPT_NAME" ]; then
    cp "$SCRIPT_DIR/$SCRIPT_NAME" "$INSTALL_DIR/$SCRIPT_NAME"
    chmod +x "$INSTALL_DIR/$SCRIPT_NAME"
    echo -e "${GREEN}✅ Script installed to $INSTALL_DIR/$SCRIPT_NAME${NC}"
else
    echo -e "${RED}❌ Error: $SCRIPT_NAME not found in $SCRIPT_DIR${NC}"
    exit 1
fi

# Create Claude config directory if it doesn't exist
echo "📁 Creating Claude config directory..."
mkdir -p "$CLAUDE_CONFIG_DIR"

# Backup existing settings if they exist
if [ -f "$CLAUDE_SETTINGS" ]; then
    BACKUP_FILE="$CLAUDE_SETTINGS.backup.$(date +%Y%m%d_%H%M%S)"
    echo "💾 Backing up existing settings to $BACKUP_FILE"
    cp "$CLAUDE_SETTINGS" "$BACKUP_FILE"
fi

# Create or update settings.json
echo "⚙️  Configuring Claude Code hooks..."

if command -v jq &> /dev/null; then
    # Use jq for proper JSON manipulation
    if [ -f "$CLAUDE_SETTINGS" ]; then
        # Update existing settings
        jq --arg cmd "$INSTALL_DIR/$SCRIPT_NAME \"\$CLAUDE_STOP_REASON\" \"\$CLAUDE_TRANSCRIPT\"" \
           '.hooks.Stop = [{"matcher": "", "hooks": [{"type": "command", "command": $cmd}]}]' \
           "$CLAUDE_SETTINGS" > "$CLAUDE_SETTINGS.tmp" && mv "$CLAUDE_SETTINGS.tmp" "$CLAUDE_SETTINGS"
    else
        # Create new settings file
        cat > "$CLAUDE_SETTINGS" << EOF
{
  "hooks": {
    "Stop": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "$INSTALL_DIR/$SCRIPT_NAME \"\$CLAUDE_STOP_REASON\" \"\$CLAUDE_TRANSCRIPT\""
          }
        ]
      }
    ]
  }
}
EOF
    fi
else
    # Fallback: simple file creation (will overwrite existing file)
    cat > "$CLAUDE_SETTINGS" << 'EOF'
{
  "hooks": {
    "Stop": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "~/.local/bin/claude-slack-notify.sh \"$CLAUDE_STOP_REASON\" \"$CLAUDE_TRANSCRIPT\""
          }
        ]
      }
    ]
  }
}
EOF
fi

echo -e "${GREEN}✅ Claude settings updated${NC}"
echo ""

# Check if SLACK_WEBHOOK_URL is set
echo "🔍 Checking environment variables..."
if [ -z "$SLACK_WEBHOOK_URL" ]; then
    echo -e "${YELLOW}⚠️  SLACK_WEBHOOK_URL is not set${NC}"
    echo ""
    echo "📝 Next steps:"
    echo "1. Get your Slack Webhook URL from https://api.slack.com/apps"
    echo "2. Add it to your shell configuration file:"
    echo ""

    # Detect shell
    if [ -n "$ZSH_VERSION" ]; then
        SHELL_CONFIG="$HOME/.zshrc"
        echo "   For Zsh (detected):"
    elif [ -n "$BASH_VERSION" ]; then
        SHELL_CONFIG="$HOME/.bashrc"
        echo "   For Bash (detected):"
    else
        SHELL_CONFIG="~/.profile"
        echo "   For your shell:"
    fi

    echo -e "   ${GREEN}echo 'export SLACK_WEBHOOK_URL=\"https://hooks.slack.com/services/YOUR/WEBHOOK/URL\"' >> $SHELL_CONFIG${NC}"
    echo -e "   ${GREEN}source $SHELL_CONFIG${NC}"
    echo ""
else
    echo -e "${GREEN}✅ SLACK_WEBHOOK_URL is already set${NC}"
fi

# Test the installation
echo ""
echo "🧪 Testing installation..."
if [ -x "$INSTALL_DIR/$SCRIPT_NAME" ]; then
    echo -e "${GREEN}✅ Script is executable${NC}"
else
    echo -e "${RED}❌ Script is not executable${NC}"
    exit 1
fi

echo ""
echo "=================================================="
echo -e "${GREEN}🎉 Installation completed successfully!${NC}"
echo "=================================================="
echo ""
echo "📚 Documentation: See README.md for usage instructions"
echo "🐛 Issues: Report at https://github.com/wonjun3991/claude-code-slack-notifications/issues"
echo ""

if [ -z "$SLACK_WEBHOOK_URL" ]; then
    echo -e "${YELLOW}⚠️  Don't forget to set your SLACK_WEBHOOK_URL environment variable!${NC}"
else
    echo "✨ You're all set! Run Claude Code to test the integration."
fi
