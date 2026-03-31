#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# ops-automation setup script
# Configures MCP servers for Claude Code
# ============================================================

echo "🔧 Setting up ops-automation agent..."
echo ""

# --- Check prerequisites ---
command -v node >/dev/null 2>&1 || { echo "❌ Node.js is required. Install from https://nodejs.org (v18+)"; exit 1; }
command -v npx >/dev/null 2>&1  || { echo "❌ npx is required. Comes with Node.js."; exit 1; }
command -v claude >/dev/null 2>&1 || { echo "❌ Claude Code CLI not found. Install: npm install -g @anthropic-ai/claude-code"; exit 1; }

NODE_VERSION=$(node -v | sed 's/v//' | cut -d. -f1)
if [ "$NODE_VERSION" -lt 18 ]; then
    echo "❌ Node.js 18+ required. You have $(node -v). Please upgrade."
    exit 1
fi

echo "✅ Prerequisites OK (Node $(node -v), Claude CLI found)"
echo ""

# --- Install Playwright MCP (user scope — works across all projects) ---
echo "📦 Registering Playwright MCP server..."
claude mcp add playwright --scope user -- npx -y @playwright/mcp@latest --headed 2>/dev/null && \
    echo "   ✅ Playwright MCP added (user scope, headed mode)" || \
    echo "   ⚠️  Playwright MCP may already be registered. Run 'claude mcp list' to check."

echo ""

# --- Install Playwright browser binaries ---
echo "🌐 Installing browser binaries (Chromium)..."
npx -y playwright install chromium 2>/dev/null && \
    echo "   ✅ Chromium installed" || \
    echo "   ⚠️  Browser install had issues. Run 'npx playwright install chromium' manually."

echo ""

# --- Optional: Slack MCP ---
echo "💬 Slack MCP setup (optional):"
echo "   Slack's official remote MCP (recommended for corporate Slack):"
echo ""
echo "   claude mcp add-json slack --scope user '{"
echo '     "type": "http",'
echo '     "url": "https://mcp.slack.com/mcp",'
echo '     "oauth": {'
echo '       "clientId": "1601185624273.8899143856786",'
echo '       "callbackPort": 3118'
echo '     }'
echo "   }'"
echo ""
echo "   Or use the community bot-token version:"
echo "   claude mcp add slack --scope user \\"
echo '     -e SLACK_BOT_TOKEN=xoxb-your-token \\'
echo '     -e SLACK_TEAM_ID=T01234567 \\'
echo '     -- npx -y @modelcontextprotocol/server-slack'
echo ""
echo "   Or skip Slack MCP — the agent can use Playwright to open Slack in the browser."
echo ""

# --- Done ---
echo "============================================================"
echo "✅ Setup complete!"
echo ""
echo "To start the agent:"
echo "   cd $(pwd)"
echo "   claude"
echo ""
echo "First commands to run inside Claude Code:"
echo "   /auth-setup                    — login to all tools (once per session)"
echo "   /sync-meeting \"Title\" \"email\"  — sync a meeting to SFDC"
echo "   /check-intercom 5             — scan Intercom for CC intent"
echo "   /daily-scan                   — batch sync all today's meetings"
echo "============================================================"
