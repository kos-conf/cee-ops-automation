# Ops Automation Agent

Zero-code browser automation for post-meeting Salesforce updates, Zoom transcript summaries, and Intercom-to-SalesLoft cadence workflows — powered entirely by Claude Code + Playwright MCP.

**No API keys. No selectors. No application code.** Just markdown files and a browser.

## How It Works

```
You (Claude Code CLI)
  │
  ├─ /auth-setup         → Opens browser, you login to SFDC/Zoom/Intercom/SalesLoft
  ├─ /sync-meeting        → Checks Zoom recording → summarizes → logs in SFDC
  ├─ /check-intercom      → Reads closed convos → classifies intent → adds to SalesLoft cadence
  ├─ /zoom-summary        → Standalone transcript pull + summary
  └─ /daily-scan          → Reads calendar → batch syncs all meetings
        │
        ▼
  Playwright MCP (accessibility tree, no selectors)
        │
        ▼
  Real browser (Chromium, headed, you can watch + intervene)
```

## Prerequisites

- **Node.js 18+** — https://nodejs.org
- **Claude Code CLI** — `npm install -g @anthropic-ai/claude-code`
- **Claude Pro or Max subscription** (or Anthropic API key)
- Access to: Salesforce, Zoom, Intercom, SalesLoft, Google Calendar (via browser login)

## Quick Start

```bash
# Clone
git clone <your-repo-url> ops-automation
cd ops-automation

# Run setup (registers MCP servers, installs browser)
chmod +x setup.sh
./setup.sh

# Start the agent
claude

# Inside Claude Code — first run of the day
/auth-setup

# After a meeting
/sync-meeting "Q3 Pipeline Review" "jane@acme.com"

# End of day Intercom scan
/check-intercom 10

# Or batch everything
/daily-scan
```

## Project Structure

```
ops-automation/
├── CLAUDE.md                              # Agent instructions & navigation patterns
├── .mcp.json                              # Shared Playwright MCP config
├── setup.sh                               # One-time setup script
├── README.md                              # This file
└── .claude/
    └── skills/
        ├── auth-setup/SKILL.md            # /auth-setup — browser login to all tools
        ├── sync-meeting/SKILL.md          # /sync-meeting — main post-meeting flow
        ├── check-intercom/SKILL.md        # /check-intercom — intent → cadence
        ├── zoom-summary/SKILL.md          # /zoom-summary — standalone transcript pull
        └── daily-scan/SKILL.md            # /daily-scan — batch calendar scan
```

## Slash Commands

### `/auth-setup`
Opens Salesforce, Zoom, Intercom, SalesLoft, and Google Calendar in browser tabs.
You login manually once. Cookies persist for the session. Run this first each day.

### `/sync-meeting [title] [email]`
The main workflow:
1. Searches Zoom recordings for a matching transcript
2. If found: extracts and summarizes the transcript
3. If not found: asks you for meeting notes
4. Finds the matching Salesforce Contact/Lead record
5. Logs a "Completed" activity with the summary
6. Optionally attaches the summary as a Note

### `/check-intercom [count]`
Scans the last N closed Intercom conversations:
1. Reads full conversation text + contact info
2. Classifies intent for Confluent Cloud subscription interest
3. HIGH or MEDIUM confidence → adds to SalesLoft "Confluent Cloud Follow-up" cadence
4. Reports all decisions with evidence

### `/zoom-summary [keyword]`
Standalone Zoom transcript → summary. Doesn't touch Salesforce.
Useful for internal meetings or quick reference.

### `/daily-scan [YYYY-MM-DD]`
End-of-day batch workflow:
1. Reads Google Calendar for all completed external meetings
2. Lets you pick which ones to sync
3. Runs /sync-meeting for each selected meeting
4. Optionally runs /check-intercom at the end
5. Generates a full daily ops summary

## How the "No Selectors" Approach Works

The Playwright MCP server reads the browser's **accessibility tree** — a structured
representation of every interactive element on the page. Claude sees:

```
button "Save" [role: button]
combobox "Search Salesforce" [role: combobox]
link "John Smith" [role: link]
textbox "Subject" [role: textbox]
```

Instead of `document.querySelector('#btn-save-sfdc-v2')`, Claude clicks the button
named "Save". When Salesforce redesigns their UI, the button still says "Save" —
nothing breaks.

## Customization

### Different Salesforce URL
Edit `CLAUDE.md` — change `confluent.my.salesforce.com` to your org's URL.

### Different SalesLoft Cadence Name
Edit `.claude/skills/check-intercom/SKILL.md` — search for "Confluent Cloud Follow-up"
and replace with your cadence name.

### Different Intent Signals
Edit the classification criteria in `.claude/skills/check-intercom/SKILL.md` and
the matching section in `CLAUDE.md`.

### Add Slack Notifications
If you've set up the Slack MCP server, you can modify any skill to include a
"send a Slack message to #ops-automation with the summary" step.

## Troubleshooting

**"Playwright MCP not found"**
Run: `claude mcp list` — if playwright isn't listed, run setup.sh again.

**Browser doesn't open**
Make sure you used `--headed` flag. Check: `claude mcp get playwright`

**Auth expires mid-session**
Claude will detect login pages and ask you to re-authenticate. Just login
in the browser window and tell Claude "done".

**Wrong element clicked**
Claude asks for confirmation when unsure. If it clicks wrong, just tell it
what happened and it'll retry by re-reading the page state.

**SFDC record not found**
The agent searches by email first, then by domain. If neither works, it asks
you to paste the record URL directly.

## Team Rollout

1. Push this repo to your team's Git.
2. Each rep clones and runs `./setup.sh` once.
3. Each rep runs `claude` → `/auth-setup` at start of day.
4. Done. No infrastructure, no shared services, no API admin required.

## License

Internal tooling. Modify freely for your team's needs.
