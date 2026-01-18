# Examples

This directory contains example configurations and customization samples for Claude Code Slack notifications.

## Files

### Configuration Examples

1. **global-settings.json**
   - Location: `~/.claude/settings.json`
   - Applies to all Claude Code projects on your system
   - Use this for system-wide notification setup

2. **project-settings.json**
   - Location: `PROJECT_ROOT/.claude/settings.json`
   - Overrides global settings for a specific project
   - Use this when you want different behavior for different projects

### Custom Scripts

3. **custom-script.sh**
   - Enhanced notification script with additional features:
     - Git branch and commit information
     - User and hostname information
     - More detailed context
     - Custom message formatting

   To use this custom script:
   ```bash
   cp examples/custom-script.sh ~/.local/bin/claude-slack-notify-custom.sh
   chmod +x ~/.local/bin/claude-slack-notify-custom.sh
   ```

   Then update your settings.json to use the custom script:
   ```json
   {
     "hooks": {
       "Stop": [
         {
           "matcher": "",
           "hooks": [
             {
               "type": "command",
               "command": "~/.local/bin/claude-slack-notify-custom.sh \"$CLAUDE_STOP_REASON\" \"$CLAUDE_TRANSCRIPT\""
             }
           ]
         }
       ]
     }
   }
   ```

## Customization Ideas

### 1. Filter by Stop Reason

Only send notifications for specific stop reasons:

```json
{
  "hooks": {
    "Stop": [
      {
        "matcher": "error|failed",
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
```

### 2. Multiple Webhooks for Different Projects

Create different scripts for different Slack channels:

```bash
# ~/.local/bin/claude-slack-notify-frontend.sh
export SLACK_WEBHOOK_URL="https://hooks.slack.com/services/YOUR/FRONTEND/WEBHOOK"
~/.local/bin/claude-slack-notify.sh "$1" "$2"
```

Then in your frontend project's `.claude/settings.json`:
```json
{
  "hooks": {
    "Stop": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "~/.local/bin/claude-slack-notify-frontend.sh \"$CLAUDE_STOP_REASON\" \"$CLAUDE_TRANSCRIPT\""
          }
        ]
      }
    ]
  }
}
```

### 3. Add Custom Metadata

Modify the notification script to include:
- Build status
- Test results
- Code coverage metrics
- Deployment information
- Performance metrics

### 4. Integration with CI/CD

Use the same script in your CI/CD pipeline to get notifications for automated tasks.

## Testing Your Configuration

Test your notification setup:

```bash
# Test the script directly
SLACK_WEBHOOK_URL="your_webhook_url" \
  ~/.local/bin/claude-slack-notify.sh "completed" "This is a test notification"

# Test with Claude Code
claude "Create a simple test file" --auto-approve
```

## Slack Message Formatting

The scripts use Slack's Block Kit for rich formatting. You can customize the blocks to include:

- Different layouts
- Images and media
- Interactive elements (buttons, select menus)
- Rich text formatting
- Context blocks
- Section blocks with accessories

See [Slack Block Kit Builder](https://app.slack.com/block-kit-builder) for interactive design.

## Troubleshooting

If notifications aren't working:

1. Check webhook URL is set:
   ```bash
   echo $SLACK_WEBHOOK_URL
   ```

2. Test the webhook manually:
   ```bash
   curl -X POST -H 'Content-type: application/json' \
     --data '{"text":"Test"}' \
     $SLACK_WEBHOOK_URL
   ```

3. Check script permissions:
   ```bash
   ls -l ~/.local/bin/claude-slack-notify.sh
   ```

4. Verify settings.json syntax:
   ```bash
   cat ~/.claude/settings.json | jq .
   ```
