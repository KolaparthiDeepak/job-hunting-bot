# Job Hunting Bot (n8n) — Local Setup

Local replica of the project from RoadsideCoder's video
["I Built a Job Hunting Bot with n8n (Full Tutorial)"](https://youtu.be/L5OmrG7z44c).

Every day at 5 PM the workflow:

1. Downloads your resume (PDF) from Google Drive and extracts its text.
2. Reads your job preferences (keyword, location, experience level, remote, job type, easy apply) from a Google Sheet.
3. Builds a LinkedIn job-search URL from those preferences and scrapes the last 24 hours of job postings.
4. For each job: fetches the posting page, extracts title/company/location/description, and asks **Google Gemini** to score the match against your resume (1–100) and write a tailored cover letter.
5. Appends every job + score + cover letter to a Google Sheet.
6. Sends a **Telegram** message for any job scoring above 50, with the apply link and cover letter.

## Setup from a fresh clone

Requirements: **Node.js 20+** and npm (check with `node --version`).

```bash
git clone https://github.com/KolaparthiDeepak/job-hunting-bot.git
cd job-hunting-bot
npm install
```

Import the workflow into your local n8n, then start it:

```bash
npx n8n import:workflow --input="workflows/job-application-workflow.json"
npx n8n start
```

Then open http://localhost:5678/signin (the bare `/` URL shows "Cannot GET /" in this n8n version — use `/signin`). On first launch n8n asks you to create a local owner account (stored only on your machine).

> **Windows shortcut:** if you have the portable Node runtime in `tools\node` (not included in this repo — it's machine-specific), you can just double-click `start-n8n.bat` instead of the `npx` commands above.

The workflow **Job Application Workflow** is imported but inactive. Before it can run you must connect your own accounts (below) — no credentials are shipped in this repo.

> ⚠️ **Credentials are never committed.** The `.n8n/` folder (n8n's encryption key + database with your Google/Gemini/Telegram tokens) is git-ignored. Each machine holds its own credentials locally. Never commit that folder.

## One-time credential setup

### 1. Google Drive + Google Sheets (OAuth)

1. Go to https://console.cloud.google.com → create a project.
2. Enable the **Google Drive API** and **Google Sheets API** (APIs & Services → Library).
3. APIs & Services → OAuth consent screen → External → add your Gmail as a test user.
4. Credentials → Create Credentials → **OAuth client ID** → Web application.
   - Authorized redirect URI: `http://localhost:5678/rest/oauth2-credential/callback`
5. In n8n, open the **Download file** node → Credential → Create new → paste Client ID/Secret → Sign in with Google.
6. Reuse the same credential on the two Google Sheets nodes (**Get row(s) in sheet**, **Append or update row in sheet**).

### 2. The Google Sheet

Create a spreadsheet (e.g. "Job Search n8n") with two tabs:

- **Filter** — one data row with these columns:
  | Keyword | Location | Experience Level | Remote | Job Type | Easy Apply |
  |---|---|---|---|---|---|
  | frontend developer | India | Entry level, Associate | Remote, Hybrid | Full-time | yes |

  Valid values — Experience Level: `Internship, Entry level, Associate, Mid-Senior level, Director, Executive`; Remote: `On-Site, Remote, Hybrid`; Job Type: `Full-time, Part-time, Contract, Temporary, Internship`. Leave a cell blank to skip that filter (don't delete the column).

- **Result** — header row only:
  | Title | Company | Location | Link | Score | Description | Cover Letter |
  |---|---|---|---|---|---|---|

Then in n8n, point **Get row(s) in sheet** at the *Filter* tab and **Append or update row in sheet** at the *Result* tab of *your* spreadsheet (the imported workflow still references the author's sheet).

### 3. Your resume

Upload your resume PDF to Google Drive, copy its share link, and paste it into the **Download file** node (File → By URL).

### 4. Google Gemini API key

1. Get a free key at https://aistudio.google.com/apikey.
2. In n8n, open the **Google Gemini Chat Model** node → Credential → Create new → paste the key.

### 5. Telegram bot

1. In Telegram, message **@BotFather** → `/newbot` → pick a name → copy the bot token.
2. In n8n, open **Send a text message** → Credential → Create new → paste the token.
3. Send any message to your new bot, then open
   `https://api.telegram.org/bot<YOUR_TOKEN>/getUpdates` in a browser and copy `message.chat.id`.
4. Put that number in the node's **Chat ID** field (currently `YOUR_TELEGRAM_CHAT_ID`).

## Test & activate

- Click **Execute workflow** in the editor to run it once manually and watch each node light up.
- When it works, flip the **Active** toggle (top right). n8n must be running (keep `start-n8n.bat` open) for the 5 PM daily trigger to fire. You can change the hour in the **Schedule Trigger** node.

## Notes

- LinkedIn occasionally returns HTTP 429 (rate limit) to scrapers — the 20-second **Wait** node between jobs is there to reduce that. If it happens, just re-run later.
- The Gemini free tier has daily request limits; if you hit them, lower the number of jobs or run less often.
