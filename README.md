<p align="center">
  <img src="assets/icon-256.png" width="128" alt="My Man icon" />
</p>

<h1 align="center">My Man</h1>

<p align="center"><b>The Mac sidekick for people and their AI agents: meetings, dictation, screenshots, and screen recording, on-device by default, all in plain markdown you own. Claude, Grok Bot, and Cursor can use it through MCP or a JSON CLI.</b></p>

<p align="center">
  <a href="https://muckstack.com/download/myman">Download for Mac</a> ·
  <a href="#for-ai-agents-claude-grok-bot-cursor">Use with AI agents</a> ·
  <a href="#building-from-source">Build from source</a> ·
  <a href="CONTRIBUTING.md">Contribute</a>
</p>

---

My Man replaces a stack of subscription tools with one local app: meeting notes (Granola-style), voice dictation (Wispr-Flow-style), screenshots with a full editor (CleanShot-style), and screen recording (Loom-style). There is no backend and no account. All AI runs on-device by default — transcription, OCR, translation, and summarization. An optional setting can send meeting notes, tasks, and Brain chat to Anthropic's or OpenAI's API using your own key, stored in your Mac's Keychain.

Everything you capture lands in **`~/MyManBrain`** as plain markdown in a git repo: meetings with speaker-attributed transcripts, notes, screenshot OCR, recording transcripts, tasks, and the people you meet with. Point Claude (or any LLM) at the folder and it knows your work. Push the repo anywhere for backup. Your data is files, forever.

## For AI agents (Claude, Grok Bot, Cursor)

My Man gives an AI agent working on a Mac (or Linux) eyes, hands, and memory, all on the local machine:

| An agent can… | How |
| --- | --- |
| Search everything the user captured (meetings, notes, screenshots with OCR, dictation, recordings) with source citations | `myman-brain` MCP server (read-only) or `node ~/MyManBrain/tools/cli.mjs` |
| Take a screenshot of a display, region, or window and get the file path back | `myman screenshot --mode agent --json` |
| Annotate an image (arrows, boxes, highlights, text, blur) from a JSON list of operations | `myman annotate --id shot-ID --ops-file ops.json --json` |
| Record the screen, pause, resume, pull frames, and export a clip | `myman record start` / `stop` / `frames` / `export` |
| Start and stop meetings, dictation, notes, tasks, timers, and reminders | `myman meeting start`, `myman note create`, `myman actions` for the rest |
| Hand work between agents with briefs, leases, and reviewer sign-off | [Multi-agent workflows](docs/multi-agent-workflows.md) |
| Record a polished product demo (auto-zoom, smooth cursor, backgrounds, music, title cards) from a short script, on Linux today | `myman demo --script steps.json` ([Linux guide](docs/linux-agents.md)) |

There are over 120 app actions. Every result is JSON with a stable error shape, every action has a strict schema (`myman actions`), and long work returns a job ID you can poll. It runs with no cloud relay, account, or API key (the optional hosted writing model in Settings → AI is the only place a key is ever entered, and it is yours).

**Permissions stay with the person.** Capture, markup, recording, and library access are separate grants in **Settings → Agents**, and they all start off. An agent can check what it's allowed to do with `myman doctor --json` or the `myman_app_capabilities` tool. It cannot turn grants on itself: no CLI action, MCP tool, or flag can. A person turns them on in Settings → Agents, or by running `myman agents grant capture` at an interactive Terminal (it refuses inside an agent or without a TTY, and asks for a typed confirmation). `myman doctor` prints the exact command for each disabled capability. See [Enabling agent access](docs/agent-cli.md#enabling-agent-access-headless-macs-and-troubleshooting).

### Connect in about a minute

Install [My Man](https://muckstack.com/download/myman), open it once, and install Node.js 22 or newer. Opening the app writes both MCP servers to `~/MyManBrain/tools/`, so no clone or npm install is needed.

**Claude Code**

```sh
claude mcp add myman-brain -- node ~/MyManBrain/tools/server.mjs
claude mcp add myman-app -- node ~/MyManBrain/tools/app-server.mjs
```

**Claude Desktop, or any other local MCP client.** Add this to the client's MCP config (for Claude Desktop that's `~/Library/Application Support/Claude/claude_desktop_config.json`) and replace `YOUR_USERNAME`:

```json
{
  "mcpServers": {
    "myman-brain": { "command": "node", "args": ["/Users/YOUR_USERNAME/MyManBrain/tools/server.mjs"] },
    "myman-app": { "command": "node", "args": ["/Users/YOUR_USERNAME/MyManBrain/tools/app-server.mjs"] }
  }
}
```

**Cursor.** This repository is an [Agent Plugin](https://agent-plugins.org): `plugin.json`, `mcp.json`, and the [`myman-brain` skill](skills/myman-brain/SKILL.md) load both servers. See [local plugin setup](integrations/brain/README.md#use-with-a-local-mcp-client).

**Grok Bot.** Use local-computer execution on the Mac and call the CLI directly, for example `node ~/MyManBrain/tools/cli.mjs status`. The [Grok Bot setup prompt](integrations/brain/README.md#use-with-grok-bot) is ready to paste.

Then try one of these:

```sh
myman doctor --json                                   # what's ready and what's granted
node ~/MyManBrain/tools/cli.mjs meetings --participant Jordan --after 2026-09-01T00:00:00-04:00
myman screenshot --mode agent --display main --json   # returns the image path
```

If `myman` isn't on the PATH, it lives at `"/Applications/My Man.app/Contents/Resources/myman"`; run that path with `install-cli` to link it into `~/.local/bin`. If the app isn't running, start it with `open -a "My Man"`. The full reference is in [CLI setup, commands, and JSON contract](docs/agent-cli.md) and the [Mac and Linux capability matrix](docs/agent-cli-parity.md). A plain-text summary for language models is in [`llms.txt`](llms.txt).

### Questions agents and people ask

**Can Claude take a screenshot on my Mac?** Yes. With My Man installed and the capture grant on, Claude Code or Claude Desktop can call `myman screenshot` (or the `myman_app_screenshot_capture` tool) and get back the image file.

**Can an agent search my meeting transcripts?** Yes. The read-only `myman-brain` server searches meetings, notes, screenshots, dictation, and recordings by time, person, keyword, or topic, and it cites the source file for every result.

**Does anything leave my computer?** My Man itself runs its AI on-device by default and has no backend. An optional setting can send meeting notes, tasks, and Brain chat to Anthropic's or OpenAI's API using your own key, stored in your Mac's Keychain. An agent receives only the excerpts and images it asks for. Whether those then go to a hosted model depends on the agent you use.

**Can an agent record my screen without asking?** No. Recording is a separate grant that starts off, and macOS also asks for Screen Recording permission.

**Does it work on Linux?** Yes, for agents. A Node companion covers screenshots, annotation, notes, Brain search, recording, and polished demos on Ubuntu/X11 and Omarchy/Hyprland. See [Linux (agents)](#linux-agents).

**Is it free and open source?** Yes. It's Apache-2.0, and agents are welcome to open pull requests (see [AGENTS.md](AGENTS.md)).

## Features

- **⌥Space launcher** — keyboard-first search with a Themes filter across screenshots/OCR, meeting transcripts and editable notes, dictation, notes, and recording transcripts/filenames. Exact matches appear first; typo and on-device semantic matches follow.
- **Themes & related captures** — conservative automatic groups from repeated titles, terminology and domains, with timelines, pinning, rename/merge and membership corrections. A small Related section connects existing documents.
- **Dictation** — hold Left ⌘, speak, release; text types into any app. On-device speech models, whisper-friendly, AI cleanup, a vocabulary that learns your proper nouns
- **Meetings** — detects Zoom / Meet / Teams / Webex / Slack huddles / Discord / FaceTime; starts listening 45s before calendar meetings but saves nothing without your explicit click; auto-stops on hang-up; named speakers, timestamps, slide snapshots, on-device summaries
- **Screenshots** — region capture, annotation editor (arrows, boxes, highlight, text, pixelate, crop, background removal), Photos-grade text selection, in-place translation
- **Screen recording** — drag any region (persistent frame outline), optional webcam bubble, mic + system audio, share-ready `.mp4` files (H.264 + one mixed AAC track, so the audio plays in Slack and browsers); narration transcribed into the brain
- **Notes** — WYSIWYG markdown, instant capture

Day-to-day details (launcher, search, notes, checklists, meeting transcripts) are in [Using My Man](docs/using-myman.md).

## Requirements

macOS 14.2+ (screen recording and translation need macOS 15+). Apple Silicon and Intel.

## Building from source

```bash
git clone https://github.com/tommy-muckstack/myman.git
cd myman
./scripts/run-dev.sh
```

`run-dev.sh` builds with SwiftPM, assembles a minimal `.app` bundle (macOS permission prompts require a real bundle with usage strings), signs it with your Developer ID if one is in your keychain (ad-hoc otherwise — expect repeated permission prompts across rebuilds), and launches it.

Plain `swift build` works for compile checks. Note: [FluidAudio](https://github.com/FluidInference/FluidAudio) is pinned to an exact version on purpose — do not bump it; later versions removed a model this app depends on.

Official releases are signed, notarized, and distributed only by the maintainer — building from source produces an unsigned local copy that cannot receive auto-updates.

## CLI and agent automation

Agents can use MyMan's tools through a local CLI, with structured results and
separate capture, markup, recording and library permissions in **Settings → Agents**.
These grants start off. macOS permissions still apply. The ordinary bare commands
and `myman://` URLs retain their existing interactive behavior.

```sh
"/Applications/My Man.app/Contents/Resources/myman" doctor --json
myman screenshot --mode agent --display main --region 0,0,1200,800 --json
myman annotate --id shot-ID --ops-file ops.json --clipboard --json
myman meeting start --title "Design review" --json
myman meeting stop --session-id RETURNED-ID --json
myman note create --title "Follow-ups" --body-file body.md --json
myman actions  # Complete schemas and required permissions, including fonts/tasks/themes
```

Requires Node.js 22+ on the Mac. The installed helper contains everything else;
no source checkout or npm installation is needed. See [setup, commands and
JSON contract](docs/agent-cli.md), [capability matrix](docs/agent-cli-parity.md),
and [GrokBot marketplace preparation](docs/grok-bot-marketplace.md).

## My Man Brain plugin

The optional [Brain plugin](integrations/brain/README.md) lets agents collect
meetings, notes, complete tasks, dictation, screenshots, and saved Themes by
time period, people, keywords, and topic, with source citations. Agents can
read full evidence and explicitly inspect original screenshots.
It includes a local MCP server, a JSON CLI for Grok Bot's local execution, and
a packaged skill. Requires Node.js 22+ on the Mac; update and open MyMan to
export the complete catalog. Older Brain folders work with limited coverage.

```bash
npm ci --ignore-scripts --prefix integrations/brain
node integrations/brain/cli.mjs status
```

The `myman-brain` MCP server remains read-only. The separate `myman-app` MCP server exposes the same local app actions as the CLI, protected by Settings → Agents grants. Both run locally without a cloud relay. A hosted agent such
as Grok receives the excerpts and images you ask it to retrieve; this optional integration
is separate from MyMan's on-device AI. The root Agent Plugin is the Cursor
Marketplace candidate; Node 22+ is enough for its committed MCP bundle.
See [marketplace checks and remaining host tests](docs/grok-bot-marketplace.md)
and [paste-ready listing copy](docs/marketplace-submission.md). Cursor/GrokBot
client activation and marketplace acceptance are separate from local CLI/MCP
verification. Grok Bot must execute on the Mac containing the Brain.

On plugin updates, follow the [Cursor marketplace release policy](docs/cursor-marketplace-release.md); shipping the Mac app does not update the marketplace listing.

Each installation reads that user's own `~/MyManBrain`. The public repository
contains the app and companion source, not anyone's Brain data or credentials;
no maintainer account or connection to the maintainer's Mac is needed.

### Optional private voice replies (Chatterbox beta)

Open the launcher, use the search field, then choose **Chat β**. Text chat is
ephemeral. To hear local voice replies, run `./scripts/install-chatterbox.sh`
once and `./scripts/run-chatterbox.sh` while using Chat. The companion binds
only to `127.0.0.1`; no prompt, transcript, or API key is sent to a service by the voice companion. (Chat answers themselves stay on-device unless you turn on the hosted writing model under Settings → AI.)

### Release diagnostics

`scripts/build-direct.sh` uploads dSYMs for My Man and bundled Sparkle helpers
to Sentry when `MM_SENTRY_AUTH_TOKEN` is set in gitignored `secrets.env` (or
`SENTRY_AUTH_TOKEN` is provided in CI). Create a Sentry internal integration
token with `org:read` and `project:releases` scopes. Symbol-upload failures do
not block signing or publishing a release.

## Privacy

All AI runs on-device by default (speech models, Vision OCR, Apple Translation, Foundation Models). An optional setting can send meeting notes, tasks, and Brain chat to Anthropic's or OpenAI's API using your own key, stored in your Mac's Keychain; nothing is sent while it is off, and live notes during a meeting always stay on-device. Captures are stored locally. Official builds send anonymous usage analytics and crash reports (counts, kinds, and durations — never your content) and check a static feed for updates. The analytics keys are injected at release-build time and are not in this repo, so builds from source send no telemetry at all.

## Acknowledgments

The meeting-capture architecture (CoreAudio process taps, diarization approach, meeting detection) is informed by the MIT-licensed [Muesli](https://github.com/Muesli-HQ/muesli) project. Built with [FluidAudio](https://github.com/FluidInference/FluidAudio), [GRDB](https://github.com/groue/GRDB.swift), [Sparkle](https://sparkle-project.org), [Amplitude](https://amplitude.com), and [Sentry](https://sentry.io).

## License

[Apache-2.0](LICENSE) © MuckStack, LLC

## Open source contributions

MyMan is **Apache-2.0 open source**. Humans and agents, including GrokBot, are welcome to propose fixes and improvements through the [public repository](https://github.com/tommy-muckstack/myman). See the [contribution guide](https://github.com/tommy-muckstack/myman/blob/main/CONTRIBUTING.md) for setup, checks and the pull request process.

### Working with multiple agents

MyMan can coordinate named agents through human-issued credentials, shared source bundles, revision guards, recording ownership and explicit handoffs. [Four example workflows and setup](docs/multi-agent-workflows.md). The agent host selects the Mac and schedules work; MyMan remains a deliberately invoked utility. These additions are in the 0.8.0 candidate and require the corresponding updated app.

### Recorded briefs and visual proof

The 0.9.0 agent candidate adds **Watch this bug and fix it** and **Turn this demo into a launch kit** workflows. Create a brief from a recording, assign a worker and independent reviewer, and return saved visual evidence for every acceptance criterion. The native workspace also exports selected results as a portable share page with a reusable starter prompt. [Setup, recipes and host verification](docs/visual-brief-workflows.md). Requires the corresponding updated app; 1.1.65 does not advertise brief actions. Public GrokBot template links and actual host dispatch/delivery remain to be verified.

## Recording highlights and drawing (1.1.116)

- Shake the mouse back and forth over a button or a line of text while recording and a rounded highlight appears around it, then fades once you stop. It is part of the cursor effects setting.
- **Draw** and **Box** on the recording pill let you scribble or draw rounded boxes on the screen; they are recorded in the video. Click the lit tool again to hand the mouse back and fade the drawings out. Window recordings capture only the window, so drawing is off there.

The 1.1.116 signed and notarized installer and Sparkle update are published.

## Local privacy hardening (1.1.115)

- The Brain export folder is kept private to the current macOS login, including existing exports created with wider folder permissions.
- My Man checks the built-in Brainz credential file on launch and rotates its token if the file is altered, linked, or too widely readable.

The 1.1.115 signed and notarized installer and Sparkle update are published.

## Capture controls (1.1.114)

- The toolbar wraps into visible rows when the window narrows. Drawing tools stay together, and Undo, Copy, and Save remain grouped at the right.
- Short windows shrink the canvas to keep controls visible. The translation panel opens below the toolbar, including when it spans multiple rows.
- Recording defaults live in **Settings → General → Recording**: source, microphone/input, system audio, camera bubble/device, and cursor effects. Screen/region recording opens area selection immediately, then starts after a cancellable three-second countdown.
- Recording controls appear below the selected area when space allows, or at the nearest available edge on the same display. Stop responds without activating My Man and shows progress while the recording is saved.

The 1.1.114 installer and Sparkle update are published.

## Competitive workflows (1.1.113)

- Dictation adds spoken corrections, snippets, pronunciation aliases, language and microphone profiles, and guarded voice editing with undo.
- Meetings add note templates and optional enhancement of your notes. Brain chat adds document scopes, quoted citations, and saved questions.
- Recording adds window/camera selection, timed transcript editing, cuts, captions, redaction, rendered previews, and optional private video sharing through the updated personal sharing service.

The 1.1.113 installer is published. Private video sharing requires the updated personal sharing service. See [implementation details](docs/competitive-workflows-progress.md) and [release verification](https://github.com/tommy-muckstack/myman/pull/187).

## Dismissable meeting translation windows (1.1.112)

- Stopping or discarding a recording closes attached translation dialogs and releases the live transcript view, including sheets attached to an inactive floating panel.
- Live translation uses installed language models. Missing models show the original words with **Languages…** to open macOS settings and **Retry** to check again; Retry never authorizes an in-meeting download prompt.
- Uncertain speech stays unchanged, and a language check that finishes after stopping the recording cannot restart translation.

## Live translation stays quiet in English meetings (1.1.111)

- The "Download Languages to Translate" sheet no longer appears over the meeting window. One-word fragments such as "No", "Uh" or "Mm-hmm" used to be mislabelled as Portuguese, Croatian or Turkish, and each guess asked macOS to download that language. A passage now needs at least three words and a confident match before it counts as non-English.
- My Man never starts a language download on its own. When speech is in a language whose model isn't installed, the transcript shows the original words with a **Download** button; the system download sheet appears only after you click it, and each meeting starts without that permission.

## User-level Claude keys (1.1.110)

- Settings → AI gains a **Workspace ID** field for Claude. Keys that start with `sk-ant-usr-` are not tied to a workspace, so Anthropic needs the workspace id (Console → Settings → Workspaces, `wrkspc_…`) on every request; My Man now sends it. Leave the field empty for a regular `sk-ant-api` key.
- API keys survive updates. They live in the login Keychain under items that trust My Man's code signature (bundle id `com.muckstack.myman` plus the MuckStack Developer ID), and every release is signed the same way, so Sparkle updates and fresh installs of a newer version read the key without asking again. The Workspace ID and the rest of Settings → AI persist in the app's preferences the same way.

## Meeting context stream and Brainz notes (1.1.109)

- While a meeting records, the Notes tab shows **From your past**: earlier meetings with the same people, and notes, screenshots and Brainz notes that match what is being discussed. It seeds from the calendar title and attendees, then refreshes as the conversation moves to new topics (at least 40 new words and 30 seconds between refreshes). Three cards show at a time; click one to open it, dismiss any, or hide the stream for the meeting. Turn it off under Settings → General → Meetings.
- With both preview apps running, enable **Settings → General → Meetings → Show question cards above the Brainz avatar**. Keep related context on and select the same Brain folder in Library. A short question from your microphone ending in a question mark can surface a past note or meeting summary with at least two matching words. Only the title and a short excerpt appear in Brainz. These are visible during screen sharing. No live transcript or audio crosses the local socket. Hide related context to stop cards for the meeting.
- **Brainz notes** are indexed from the folder the Brainz app has open (Settings → Library → Brainz notes). My Man reads the Markdown files and never changes them. Folders named `finances`, `health`, `family`, `.claude`, `.git` and `node_modules` are skipped by default; edit the list there. Brainz notes appear in search as their own type and open in Brainz.

## Hosted writing model (1.1.109)

Settings → AI adds an optional hosted writing model, off by default. Pick Claude or OpenAI, paste your own API key (stored only in this Mac's Keychain, never in the app's files, logs or analytics), and choose which features use it: the final meeting-notes pass, task extraction from notes and dictation, and Chat with your Brain. Hosted output goes through the same evidence checks as on-device notes, and any failure falls back to the on-device path. Live notes during a meeting, dictation cleanup, scheduling, Themes, the launcher and text-selection actions always stay on-device.

## Built-in Brainz credential (1.1.108)

- At launch My Man issues a named agent called **Brainz** (once) and writes its credential to `~/Library/Application Support/MyMan/AgentIdentity/brainz.env` (mode 600). The Brainz app reads that file and passes it to the companion servers it starts, so its My Man connectors work with nothing to paste. Issuing it does not turn on "Require named agent credentials", and the grants in Settings → Agents still gate what it may do. Revoke the Brainz agent in Settings → Agents to stop it; the file is removed and it is not issued again.

Restart My Man after updating so Brainz can load the credential. The Brainz actions connector can then authenticate while **Require named agent credentials** stays enabled.

## Persistable agent credentials (1.1.107)

- `myman agents credentials status|save` and automatic load of `~/.config/myman/agent.env` (mode 600): named agent token and machine ID survive across shells so headless agents can call `myman` without re-exporting env each time (#171).
- `myman doctor` reports whether credentials are ready from the file and/or environment; saving credentials is person-only at an interactive Terminal and never auto-grants capture/markup.
- Clarifies doctor vs `AGENT_DISABLED` when the master agent switch is off.

## Agent access on headless Macs (1.1.106)

- `myman agents grant | revoke | status | open` and `myman install-cli`: the person at the Mac can allow agent capabilities from an interactive Terminal (confirmation phrase required; refuses from agents, pipes and CI). Master switch, control, calendar and people grants stay in Settings → Agents.
- `myman doctor` reports whether the app is running, whether the CLI is on PATH, current grants, and exact next-step commands; `AGENT_DISABLED` errors carry the command to run.
- `myman://settings/agents` opens the Agents settings page directly.

## Recording and screenshot fixes (1.1.105)

- Screen recordings save as share-ready `.mp4` files: H.264 video plus one mixed AAC audio track, so your voice and system audio play in Slack, browsers and on Windows (the old `.mov` carried narration on a second PCM track that most players ignored).
- The webcam bubble records from a 1080p/720p camera feed at Retina scale and is larger; capture runs at 60 fps.
- Multi-display screenshots no longer come out shifted on the shorter display (#163).
- "Create call invite", "new meeting" and similar phrases open the scheduler instead of a note.

## Reliability update (1.1.104)

- Meeting startup stays responsive when music automation is slow or unavailable.
- Stop resumes only the music players My Man successfully paused.
- Retired microphone engines release their hardware-change observers.
- Updated macOS exception reporting preserves the original AppKit exception for diagnosis.

See the [Sentry investigation](docs/sentry-investigation-2026-10-01.md) for evidence, verification, and remaining crash-diagnosis limits.

## Human and agent workflows (1.1.103 / companion 0.16.0)

Workflows and Recovery brings connection checks, selected context handoff, source-backed meeting decisions, dictation delivery history and safe continuation into My Man. Scrolling capture and floating references join keyboard/VoiceOver capture controls and scalable interface text. [Workflow guide](https://github.com/tommy-muckstack/myman/blob/main/docs/human-agent-workflows.md).

Sharing is optional and explicit: selected content can be published through a configured private sharing service with server-enforced expiration/revocation. Agent publishing has a separate disabled-by-default permission. This does not upload or host the Brain. Recipient copies cannot be recalled. [Personal sharing setup](https://github.com/tommy-muckstack/myman/tree/main/integrations/share-service).

## Linux (agents)

A local Node 22+ companion for Ubuntu/X11 and Omarchy/Hyprland: screenshots, annotations, notes, Brain search, and permission-controlled MCP. The Swift Mac app is unchanged.

Download `myman-linux-x64.tar.gz` and its `.sha256` file from the same release, then:

```sh
sha256sum -c myman-linux-x64.tar.gz.sha256
tar -xzf myman-linux-x64.tar.gz
bash myman-linux-x64/scripts/install-linux.sh
export PATH="$HOME/.local/bin:$PATH"
# As the owner, enable local commands and capture in ~/.config/myman/agents.json (all grants start off).
myman screenshot --display main --json
```

The installer lists optional Ubuntu and Arch packages and never runs sudo. [Linux setup, permissions, annotations, Omarchy, Xvfb and MCP](docs/linux-agents.md).

## Folder bridge for agents (1.1.118)

Agents that cannot reach the local control socket can send requests through the Brain folder. The bridge is **off by default**: turn on **Accept commands through the Brain folder** in Settings → Agents, with **Allow local app commands**. Sensitive actions (capture, recording, clipboard, publishing, deletes) ask you in an approval window before they run, and every request, answer and result is written to `agent/audit.log`. [Format and permission tiers](docs/agent-folder-bridge.md).

## Background performance (1.1.117)

Optional indexing yields during heavy system load, Low Power Mode, and serious
thermal pressure. Bursts of note scans and capture enrichment are coalesced.
Relationship enrichment reuses unchanged evidence and updates affected sources
instead of replacing the full relationship table. Generated Rust, Swift and
Xcode build trees are skipped by the Brain note indexer. Local diagnostics record
maintenance durations and counts without note content or file paths.

Published installers are listed on the [releases page](https://github.com/tommy-muckstack/myman/releases).
