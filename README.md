# claude-video-tools

**Ask Claude Code about a video.** Give the `watch` skill a link or a local file. It pulls timestamped frames and the transcript, and Claude answers from what is on screen and what is said.

```text
/watch https://youtu.be/eRsGyueVLvQ what is she after?
```

![Three frames that watch extracted from the short film Sintel, each with its timestamp and the caption spoken at that moment: "This blade has a dark past", "I'm searching for someone", "A dragon".](docs/images/example.jpg)

<sub>Frames and captions from a real run. <em>Sintel</em> © Blender Foundation, <a href="https://durian.blender.org/">durian.blender.org</a>, <a href="https://creativecommons.org/licenses/by/3.0/">CC BY 3.0</a>.</sub>

This is a maintained fork of [bradautomates/claude-video](https://github.com/bradautomates/claude-video) by Bradley Bonanno, started from v0.3.2.

## What this fork improves

- **Dubbed YouTube videos:** uses captions in the language actually spoken, not the alphabetically first dub.
- **YouTube auto-captions:** each line appears once instead of about three times.
- **TikTok:** finds captions that the original reports as missing.
- **`--sub-lang`:** prefers the spoken track over a machine translation.
- **Output folders with `%` in the name:** frames are extracted correctly.
- **`install-local.sh`:** installs the skill without the plugin or its session hook.

Details are in the [changelog](CHANGELOG.md).

## Install

Pick **one** method. Two copies of the skill will show up as duplicates.

### Claude Code plugin

Run these in a terminal:

```bash
claude plugin marketplace add NoviZXC/claude-video-tools
```

```bash
claude plugin install watch@claude-video
```

The marketplace is still named `claude-video`. If you already added the original one, run `claude plugin marketplace remove claude-video` first. The plugin includes a small hook that checks your setup when a session starts.

### Claude Code without the plugin

```bash
git clone https://github.com/NoviZXC/claude-video-tools
cd claude-video-tools
./install-local.sh
```

This copies the skill to `~/.claude/skills/watch`. It needs `git` and `rsync`, and it won't overwrite a copy it didn't create.

### Codex, Cursor, Copilot and other agents

With [Node.js](https://nodejs.org/en/download) installed:

```bash
npx skills add NoviZXC/claude-video-tools -g --skill watch
```

Claude Code is the main target. Other [Agent Skills](https://agentskills.io) hosts get the same files but less testing.

### Update

| Installed with | Update with |
|---|---|
| Plugin | `claude plugin marketplace update claude-video`, then `claude plugin update watch@claude-video` |
| `install-local.sh` | `git pull`, then `./install-local.sh` |
| `npx skills` | `npx skills update watch -g` |

Start a new session after installing or updating.

## Requirements

Python 3.10+, FFmpeg (with `ffprobe`) and the latest [yt-dlp](https://github.com/yt-dlp/yt-dlp). YouTube also needs a JavaScript runtime such as Deno.

| System | Command |
|---|---|
| macOS | `brew install python ffmpeg yt-dlp` |
| Ubuntu / Debian | `sudo apt install python3 ffmpeg pipx`, then `pipx install "yt-dlp[default,curl-cffi]"`, plus [Deno](https://docs.deno.com/runtime/getting_started/installation/) |
| Windows | [Python](https://www.python.org/downloads/windows/), then `winget install --id Gyan.FFmpeg --exact`, and the same for `yt-dlp.yt-dlp` and `DenoLand.Deno` |

On first use, the skill checks for these and asks how you want it to work.

## Use

Ask in plain language, or type the command. With the plugin it appears as `/watch:watch`.

```text
/watch https://youtu.be/VIDEO_ID summarize this talk
/watch ~/Movies/screen-recording.mp4 when does the UI break?
/watch talk.mp4 --start 2:15 --end 2:45 read the slide
/watch talk.mp4 --detail transcript
```

| Option | What it does |
|---|---|
| `--detail transcript` | Transcript only. Skips the video download when captions exist |
| `--detail efficient` | Fast keyframes, up to 50 |
| `--detail balanced` | Default. Scene changes, up to 100 frames |
| `--detail token-burner` | Every scene change, no cap. Uses many tokens |
| `--start T --end T` | Look at one part of the video |
| `--timestamps T1,T2` | Add frames at exact moments |
| `--resolution 1024` | Larger frames, for small on-screen text. Default is 512 px wide |
| `--sub-lang CODE` | Choose the caption language |
| `--engine local` | Never send the video to Google, even if a Gemini key is set |

[SKILL.md](skills/watch/SKILL.md) covers every option and setting, including cookies for videos that need a login.

### Videos without captions

Captions always come first. When there are none, you get a transcript only if you set up one of these:

| Backend | Where audio goes | Needs |
|---|---|---|
| WhisperX | Stays on the machine running the skill | 3 GB of disk and 8 GB of RAM. Verified on Apple Silicon only |
| Groq | Uploaded to Groq | `GROQ_API_KEY` |
| OpenAI | Uploaded to OpenAI | `OPENAI_API_KEY` |

Without a backend, Claude still sees the frames.

### Optional: let Gemini watch instead

With a `GEMINI_API_KEY`, Google's Gemini model watches the whole video and Claude relays its answer. **This sends the video to Google:** YouTube links are passed along, and any other video is uploaded.

> [!IMPORTANT]
> The setup wizard recommends Gemini. If a `GEMINI_API_KEY` is already in your environment, the skill uses it automatically. To keep videos away from Google, choose `local` in the wizard or set `WATCH_ENGINE=local` in `~/.config/watch/.env`.

## Privacy

- **Local engine:** downloading and frame extraction happen on the machine running the skill. The frames and transcript Claude reads go to your AI provider, like anything else in the conversation.
- **Gemini engine:** uploaded videos are deleted after the answer. If deletion fails, Google expires them within 48 hours.
- **Groq and OpenAI:** they receive only the extracted audio, and only from the one you choose.
- **Keys:** stored in `~/.config/watch/.env` and never written to reports.

## Limits

- It downloads the whole video even if you ask for a short part. The exception is `--detail transcript` when captions exist.
- Long videos get sparse coverage. Under 10 minutes, or a focused `--start`/`--end` range, works best.
- It samples frames, so it can miss brief events and small text changes.
- It does not work in regular claude.ai chat or in Cowork.
- In cloud sessions, many sites block the downloads.
- Sites change often. If a download fails with a 403, update yt-dlp first.

## Contributing

Found a bug? [Open an issue](https://github.com/NoviZXC/claude-video-tools/issues) with the video link, the command you used and the error. Leave out API keys and cookies.

Pull requests are welcome, including ones still waiting on the original project. A branch from any fork of `claude-video` can be [opened as a pull request here](https://github.com/NoviZXC/claude-video-tools/compare), and your commits keep your name.

```bash
python3 -m venv .venv
.venv/bin/python -m pip install pytest
.venv/bin/pytest -q
```

The tests need FFmpeg, but no network or API keys. [AGENTS.md](AGENTS.md) explains the repository layout and rules.

## Credits

[Bradley Bonanno](https://github.com/bradautomates) created the original project. This fork includes fixes by [hass-87](https://github.com/hass-87) ([#292](https://github.com/bradautomates/claude-video/pull/292)), [kevin9327](https://github.com/kevin9327) ([#272](https://github.com/bradautomates/claude-video/pull/272)) and [MrAndyPuppy](https://github.com/MrAndyPuppy) ([#259](https://github.com/bradautomates/claude-video/pull/259)).

Released under the [MIT license](LICENSE).
