# Claude Code Slack Notifications

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

Send Slack notifications when Claude Code completes tasks using hooks. Get real-time updates about your AI coding assistant's progress directly in your Slack workspace.

[English](#english) | [한국어](#korean)

---

<a name="english"></a>

## Features

- 🔔 **Automatic Notifications**: Get Slack alerts when Claude Code finishes tasks
- 🌍 **Global or Project-Specific**: Configure once globally or customize per project
- 📊 **Rich Information**: Includes stop reason and transcript summary
- ⚡ **Easy Setup**: One-command installation
- 🔒 **Secure**: Uses environment variables for sensitive data

## Prerequisites

- [Claude Code](https://claude.ai/code) installed
- Slack workspace with webhook access
- macOS, Linux, or WSL on Windows
- `curl` command available

## Quick Start

### 1. Get Your Slack Webhook URL

1. Go to [Slack API Apps](https://api.slack.com/apps)
2. Create a new app or select an existing one
3. Navigate to "Incoming Webhooks" and activate it
4. Create a new webhook URL for your desired channel
5. Copy the webhook URL (looks like: `https://hooks.slack.com/services/T00000000/B00000000/XXXXXXXXXXXX`)

### 2. Install

Clone this repository and run the installation script:

```bash
git clone https://github.com/wonjun3991/claude-code-slack-notifications.git
cd claude-code-slack-notifications
chmod +x install.sh
./install.sh
```

### 3. Configure Environment Variable

Add your Slack webhook URL to your shell configuration file:

**For Zsh (macOS default):**
```bash
echo 'export SLACK_WEBHOOK_URL="https://hooks.slack.com/services/YOUR/WEBHOOK/URL"' >> ~/.zshrc
source ~/.zshrc
```

**For Bash:**
```bash
echo 'export SLACK_WEBHOOK_URL="https://hooks.slack.com/services/YOUR/WEBHOOK/URL"' >> ~/.bashrc
source ~/.bashrc
```

### 4. Test

Run a simple Claude Code task and verify you receive a Slack notification when it completes.

## Configuration

### Global Configuration

The global configuration is located at `~/.claude/settings.json`. This applies to all projects unless overridden.

```json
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
```

### Project-Specific Configuration

Create `.claude/settings.json` in your project directory to override global settings:

```json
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
```

## Customization

### Modify the Notification Script

Edit `~/.local/bin/claude-slack-notify.sh` to customize:

- Message format
- Transcript length (default: 1000 characters)
- Slack message blocks and attachments
- Additional metadata

Example custom message:

```bash
MESSAGE="🤖 *Claude Code Task Completed*\n\n*Project:* $(basename $(pwd))\n*Reason:* ${STOP_REASON}\n*Time:* $(date '+%Y-%m-%d %H:%M:%S')\n\n*Summary:*\n${ESCAPED_TRANSCRIPT}"
```

### Available Environment Variables

The hook provides these variables:

- `$CLAUDE_STOP_REASON` - Why Claude stopped (completed, error, user_interrupted, etc.)
- `$CLAUDE_TRANSCRIPT` - Full conversation transcript
- `$CLAUDE_WORKING_DIRECTORY` - Current working directory
- `$CLAUDE_PROJECT_NAME` - Project name (if configured)

## Troubleshooting

### No notifications received

1. Check if `SLACK_WEBHOOK_URL` is set:
   ```bash
   echo $SLACK_WEBHOOK_URL
   ```

2. Test the webhook manually:
   ```bash
   curl -X POST -H 'Content-type: application/json' \
     --data '{"text":"Test message"}' \
     $SLACK_WEBHOOK_URL
   ```

3. Check script permissions:
   ```bash
   ls -l ~/.local/bin/claude-slack-notify.sh
   ```

4. Test the script directly:
   ```bash
   SLACK_WEBHOOK_URL="your_url" ~/.local/bin/claude-slack-notify.sh "test_reason" "test transcript"
   ```

### Hook not executing

1. Verify hook configuration:
   ```bash
   cat ~/.claude/settings.json
   ```

2. Check Claude Code hook documentation:
   ```bash
   claude --help hooks
   ```

### Script errors

Check the script output in Claude Code's console for error messages.

## Uninstall

```bash
# Remove the script
rm ~/.local/bin/claude-slack-notify.sh

# Remove hook configuration from ~/.claude/settings.json
# (manually edit the file to remove the Stop hook)

# Remove environment variable from your shell config
# (manually edit ~/.zshrc or ~/.bashrc)
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- [Claude Code](https://claude.ai/code) by Anthropic
- Slack API

---

<a name="korean"></a>

## 🇰🇷 한국어 가이드

Claude Code가 작업을 완료하면 Slack으로 알림을 받을 수 있는 hook 설정 도구입니다.

### 주요 기능

- 🔔 **자동 알림**: Claude Code 작업 완료 시 Slack 알림 전송
- 🌍 **전역/프로젝트별 설정**: 한 번만 설정하거나 프로젝트별로 커스터마이징
- 📊 **풍부한 정보**: 종료 사유와 작업 요약 포함
- ⚡ **간편한 설치**: 한 줄 명령으로 설치 완료
- 🔒 **보안**: 환경 변수로 민감한 정보 관리

### 빠른 시작

#### 1. Slack Webhook URL 발급

1. [Slack API Apps](https://api.slack.com/apps)에 접속
2. 새 앱을 만들거나 기존 앱 선택
3. "Incoming Webhooks" 활성화
4. 알림을 받을 채널의 webhook URL 생성
5. Webhook URL 복사 (예: `https://hooks.slack.com/services/T00000000/B00000000/XXXXXXXXXXXX`)

#### 2. 설치

```bash
git clone https://github.com/wonjun3991/claude-code-slack-notifications.git
cd claude-code-slack-notifications
chmod +x install.sh
./install.sh
```

#### 3. 환경 변수 설정

**Zsh (macOS 기본):**
```bash
echo 'export SLACK_WEBHOOK_URL="https://hooks.slack.com/services/YOUR/WEBHOOK/URL"' >> ~/.zshrc
source ~/.zshrc
```

**Bash:**
```bash
echo 'export SLACK_WEBHOOK_URL="https://hooks.slack.com/services/YOUR/WEBHOOK/URL"' >> ~/.bashrc
source ~/.bashrc
```

#### 4. 테스트

Claude Code를 실행하고 작업이 완료되면 Slack 알림이 오는지 확인합니다.

### 설정 위치

- **전역 설정**: `~/.claude/settings.json` (모든 프로젝트에 적용)
- **프로젝트별 설정**: `프로젝트디렉토리/.claude/settings.json` (전역 설정 오버라이드)

### 커스터마이징

`~/.local/bin/claude-slack-notify.sh` 파일을 수정하여:

- 메시지 포맷 변경
- 전송할 정보 추가/제거
- 프로젝트 이름, 시간 등 메타데이터 추가

예시:

```bash
MESSAGE="🤖 *Claude Code 작업 완료*\n\n*프로젝트:* $(basename $(pwd))\n*종료 사유:* ${STOP_REASON}\n*시간:* $(date '+%Y-%m-%d %H:%M:%S')\n\n*요약:*\n${ESCAPED_TRANSCRIPT}"
```

### 문제 해결

#### 알림이 오지 않는 경우

1. 환경 변수 확인:
   ```bash
   echo $SLACK_WEBHOOK_URL
   ```

2. Webhook 수동 테스트:
   ```bash
   curl -X POST -H 'Content-type: application/json' \
     --data '{"text":"테스트 메시지"}' \
     $SLACK_WEBHOOK_URL
   ```

3. 스크립트 권한 확인:
   ```bash
   ls -l ~/.local/bin/claude-slack-notify.sh
   ```

### 제거

```bash
# 스크립트 삭제
rm ~/.local/bin/claude-slack-notify.sh

# ~/.claude/settings.json에서 hook 설정 제거 (수동 편집)

# ~/.zshrc 또는 ~/.bashrc에서 환경 변수 제거 (수동 편집)
```

## 라이센스

MIT License - 자세한 내용은 [LICENSE](LICENSE) 파일을 참조하세요.
