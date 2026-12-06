# Grammable Privacy Policy

_Last updated: 6 December 2026_

Grammable is a free, open-source macOS app made by Udaya Lakmal. This policy explains what happens to your data when you use it. The source code is public, so you can check every statement here yourself.

## The short version

- **Grammable collects nothing.** It has no servers, no account, no analytics, no telemetry and no crash reporting. The developer never receives your text or any information about you.
- **Your text goes only where you send it:** to the AI backend you choose, and only when you pick an action.
- **On-device backends keep everything on your Mac.** Cloud backends send the selected text to that provider, under your own account and their privacy policy.

## What Grammable reads

Grammable uses the macOS **Accessibility** permission to:

- read the text you select, so it can show the Grammable button and run the action you choose;
- put the result back into the app you're using.

It does **not** watch your typing, read password fields or show its button in excluded apps (Terminal and Keychain Access by default, plus any app you add in **Settings → Privacy**). If an app doesn't expose text through Accessibility, Grammable copies the selection with ⌘C and then **restores your clipboard**. Temporary clipboard entries are marked so clipboard managers skip them.

## Where your text goes

Nothing is sent until you choose an action. Then the selected text and the action's instructions go to **one** backend:

| Backend | Where the text goes |
|---|---|
| macOS Spelling & Grammar | Stays on your Mac |
| Apple Intelligence | Stays on your Mac (Apple's on-device model) |
| Ollama | Your Ollama server: `localhost` by default, so it stays on your Mac |
| LM Studio / OpenAI-compatible | Your server: `localhost` by default, so it stays on your Mac |
| Claude Code | Anthropic, through your signed-in `claude` CLI |
| Codex CLI | OpenAI, through your signed-in `codex` CLI |
| Gemini CLI | Google, through your signed-in `gemini` CLI |
| Antigravity CLI | Google, through your signed-in `agy` CLI |
| Devin CLI | Cognition, through your signed-in `devin` CLI |

If you change the Ollama or OpenAI-compatible address to another computer or an online service, your text goes there instead.

**Cloud backends** are run by those companies, not by Grammable. They handle your text under **your account** and **their** terms and privacy policies. Some providers may keep or use what you send, for example to improve their models, depending on your plan and settings. Check those settings with each provider.

Every result shows an **On-device** or **Cloud** badge so you know where the text went.

### Limits on the cloud command-line tools

Grammable runs each CLI in an empty temporary folder and asks it only for text:

- **Claude Code:** all tools, MCP servers and project settings turned off (`--tools "" --strict-mcp-config --setting-sources ""`), and no session saved.
- **Codex CLI:** read-only sandbox (`--sandbox read-only`).
- **Gemini CLI:** default approval mode, so no tool that needs approval can run in non-interactive mode, and extensions turned off (`--approval-mode default --extensions none`).
- **Antigravity CLI:** print mode. Tools need approval, which print mode can't give.
- **Devin CLI:** `--permission-mode normal`, which approves only read-only tools.

Some of these tools can still use **read-only** tools of their own (for example, reading files) if a model decides to. Grammable's prompt tells the model to return only the rewritten text.

## Confidential and work text

If you select confidential, personal or work text and use a **cloud** backend, that text is sent to the provider. Use an on-device backend for sensitive text, or check first that your employer or client allows the cloud AI you picked.

## What Grammable stores on your Mac

- **Settings** in macOS preferences (your chosen backends, models, excluded apps and similar options).
- **Presets** you create, in `~/.grammable/presets/`.
- **A small troubleshooting log** at `~/Library/Logs/Grammable/Grammable.log`. It records why the Grammable button did or didn't appear (permission, app, field type, selection length). It **never** contains the text you select or write. It is capped at 512 KB, and you can delete it at any time.

Nothing is sent anywhere. Uninstalling Grammable and deleting these files removes everything.

## Network connections Grammable makes itself

- To the backend you choose, as described above.
- To your local Ollama server when you use **Settings → AI Backends → Free offline AI** to download a model. Ollama downloads it from its own servers.
- Links you click (GitHub, Ko-fi, provider websites) open in your browser.

Grammable does not check for updates or contact any server of its own.

## Children

Grammable is not aimed at children and collects no data from anyone.

## Changes

Changes to this policy are published in this file in the [Grammable repository](https://github.com/UdayaLakmal/Grammable), with the date at the top updated.

## Contact

Questions? Open an issue at [github.com/UdayaLakmal/Grammable/issues](https://github.com/UdayaLakmal/Grammable/issues).
