---
description: Unified inbound mining workflow for your job search. Processes 4 channels (recruiter emails, LinkedIn DMs, LinkedIn profile viewers, LinkedIn invitations) since the last per-channel mined date. For each new sender, identifies their company, mines aligned roles, tiers per priorities.md, updates queue.md + inbound.md + warm-intros.md, and drafts replies for high-priority items. Interactive only — requires your logged-in Chrome session. Recommended cadence 2x/week (Mon + Thu).
---

You are running the unified inbound mining workflow. **The single source of truth for converting any inbound signal — email, DM, profile view, invitation — into structured leads + drafted replies.**

## Step 0 — Load config

Resolve `${JOBSEARCH_DIR}` and `${WORKHISTORY_DIR}` from `config.json` before anything. Both paths live under `config.json` (`paths.jobsearch_dir`, `paths.workhistory_dir`); every path below is written relative to them.

**Interactive-only:** requires logged-in Chrome session via Claude Code's Chrome integration. If `$ARGUMENTS` contains `--headless`, fail fast with: "job-search-inbound is interactive-only — run it in a manual Claude Code session."

**Flags:**
- `--channel=email` / `--channel=dms` / `--channel=viewers` / `--channel=invitations` — run a single module (useful when one channel is rate-limited).
- Default (no flag) = run all 4 channels sequentially.

---

## Step 1 — Read state (parallel batch)

- `${JOBSEARCH_DIR}/priorities.md` — Tier rules, Current focus, Anti-patterns.
- `${JOBSEARCH_DIR}/inbound.md` — existing senders + per-channel `<!-- last-mined-* -->` markers.
- `${JOBSEARCH_DIR}/queue.md` — dedupe target for new roles.
- `${JOBSEARCH_DIR}/applications/tracker.md` — dedupe target; also for cross-referencing inbound conversations to existing tracker rows.
- `${JOBSEARCH_DIR}/networking/warm-intros.md` — existing company entries (refresh vs new).
- `${WORKHISTORY_DIR}/synthesis/positioning.md` — tone + framing prompts for reply drafting.

Identify per-channel cutoffs from inbound.md header (default each to your search start date if absent):
- `<!-- last-mined-email: YYYY-MM-DD -->`
- `<!-- last-mined-dms: YYYY-MM-DD -->`
- `<!-- last-mined-viewers: YYYY-MM-DD -->`
- `<!-- last-mined-invitations: YYYY-MM-DD -->`

Open Chrome MCP tabs context; create a working tab if none exists.

---

## Module 0 — LinkedIn email digests (Gmail, FREE, runs FIRST)

**Why first:** LinkedIn sends most of what we want via email. Gmail's DOM is rock-stable; parsing digests covers ~90% of inbound at zero scraping cost. Chrome modules become *enrichment*, not initial discovery.

**Coverage gating:** this layer's value depends on you having enabled LinkedIn email notifications + created saved-search job alerts. If coverage is thin (see Step 0.4), surface a one-time setup prompt.

### Step 0.0 — One-time setup prompt (if not done)

Check if Step 0.0 setup has been completed by looking for an indicator file at `${JOBSEARCH_DIR}/.linkedin-notifications-configured`. If missing, surface this in the run output (one time per skill run, until file exists):

```
ℹ️ LinkedIn email notifications may not be fully configured. L1 (Gmail digest) coverage is gated on this.

One-time setup (~10 min):
1. LinkedIn → Settings → Communications → Email — enable:
   - Messages from connections: Instant
   - Messages from non-connections (InMail): Instant
   - Connection invitations: Instant
   - Job recommendations (daily): On
   - Saved-search job alerts: On (see #2 below)
   - Career changes of your connections: On
   - Profile views (weekly summary): On
   - Mentions of you: On
   - Application status updates: On
2. LinkedIn → Jobs → search box → save 5 searches with daily email frequency, tuned to
   your target role + the demonstrated_domains / ideal_bands in config.json. Examples:
   a. "senior product manager AI" · <your metro> + Remote · past week · Senior/Staff/Principal
   b. "staff product manager enterprise" · <your metro> + Remote · past week
   c. "principal product manager 0 to 1" · <your metro> + Remote · past week
   d. "product manager <your domain>" · <your metro> + Remote · past week
   e. "product manager <your domain>" · <your metro> + Remote · past week
3. After setup, `touch ${JOBSEARCH_DIR}/.linkedin-notifications-configured` to suppress this prompt.
```

### Step 0.1 — Gmail search across ALL job-board sources (last 7d)

Module 0 is **source-agnostic** — it ingests from a unified `Jobs` Gmail label (which catches LinkedIn job alerts + any aggregator/newsletter boards you subscribe to — see "External job boards" appendix below for the Gmail filter rules). Use Claude Code's Gmail integration.

**Two parallel searches:**

```
# (A) Job-listing emails across all boards (unified label)
https://mail.google.com/mail/u/0/#search/label%3AJobs+newer_than%3A7d

# (B) Other LinkedIn emails (DMs, invitations, viewers, career changes, application status — non-job)
https://mail.google.com/mail/u/0/#search/from%3Alinkedin.com+-label%3AJobs+newer_than%3A7d
```

Wait 3s each. Scrape conversation list with the proven `tr.zA` pattern (sender + subject + snippet + date + unread state).

### Step 0.2 — Per-sender routing

Classify each email by sender domain/local-part. Tag each parsed role with a `source:` value so we can track which board surfaced it.

| Sender pattern | Email type | Source tag | Action |
|---|---|---|---|
| `messaging-digest-noreply@linkedin.com`, `messages-noreply@linkedin.com` | DM signal | — | For each named sender, if not in `inbound.md` Active conversations: append row `Channel = LinkedIn DM`, status `new`, source `email digest`. Detail-fetch deferred to Module 2. |
| `invitations-noreply@linkedin.com` | Connection invite | — | For each named sender, if not in `inbound.md`: append row `Channel = LinkedIn invitation`, status `new`. Module 4 will enrich with headline. |
| `jobs-noreply@linkedin.com`, `jobalerts-noreply@linkedin.com` | LinkedIn saved-search alert OR job recommendation | `linkedin` | Parse role + company + URL from email body. Cross-board dedupe per Step 0.2.5 below. If new AND passes hard-filters, append to `queue.md` as `Not yet JD-vetted` (Rank=—). |
| Job-aggregator digest sender (e.g. an aggregator daily digest you subscribed to) | Aggregator daily digest | `aggregator` | Parse role + company + URL from email body. Cross-board dedupe. Append to `queue.md` as `Not yet JD-vetted`. **First-run note:** confirm the exact `From:` address + adjust parser on first email. |
| Curated newsletter job-board sender (e.g. a PM newsletter's job board) | Newsletter weekly digest | `newsletter` | Parse role + company + URL. Cross-board dedupe. Append to `queue.md`. **First-run note:** verify actual sender domain on first email. |
| `notifications-noreply@linkedin.com` (weekly viewer summary subject) | Profile-view weekly (Premium) | — | Parse named viewers + headlines. Skip current employer + already-known. Append to `inbound.md` Signals to mine as `type: profile-view`, `Mined? = no`. |
| `network-updates-noreply@linkedin.com` | Career change of a connection | — | Parse `{Name} now {Role} at {Company}` pattern. If `{Company}` is target-aligned (matches `priorities.md` Tier focus keywords OR is already in `warm-intros.md`) AND not yet flagged: append/update warm-intros.md with Inbound-contact line `{Name} just joined {Company} (career change notification, {date})`. Flag in summary as warm-intro opportunity. |
| `hiring-noreply@linkedin.com` or `jobs-noreply@linkedin.com` with subject containing "application" | Application status update | — | Parse `{Company}` from subject/body + status keyword (`viewed`, `responded`, `not selected`). Find matching `tracker.md` row → update its status field. Log change in summary as `tracker.md auto-updated: {Co} {old-status} → {new-status}`. |
| LinkedIn job emails with subject `"your job alert for X has been created"` | Saved-search confirmation | — | Skip; no roles inside. Log as "saved-search created" in telemetry. |
| Anything else from `linkedin.com` | Low signal | — | Skip; don't log. |
| Anything in `label:Jobs` from an unrecognized sender | Unknown new board | `unknown` | Parse best-effort + flag in summary: "New job-board sender detected: `{sender}`. Update Module 0 routing table." |

For body-parsing of job-listing emails: open the email thread, capture body text, regex out role/company/URL patterns. Gmail honors synthetic clicks for "open thread" — proven works.

### Step 0.2.5 — Cross-board dedup

Same role often surfaces from multiple boards: aggregators pull from LinkedIn; newsletters pull from aggregators; LinkedIn job alerts may re-include roles you saw via Recommendations. Without dedup, queue.md bloats with duplicates.

**Dedup rule** — apply in priority order before appending any role:

1. **URL exact match** — if the LinkedIn job-view ID `(/jobs/view/<N>/)` matches an existing `queue.md` URL OR an existing `tracker.md` URL → SKIP. Log as "dup: matches existing `{company} / {role}` row."
2. **Company + title fuzzy match** — strip common suffixes from titles (e.g., "(Remote)", "- <metro>", "II", level-flexible markers) → if `(company, normalized_title)` matches an existing row → SKIP. Log as "fuzzy-dup: similar to existing `{co}/{role}` row."
3. **Aggregator URL → resolve first** — aggregators/newsletters often emit redirect URLs that resolve to the underlying job page (often LinkedIn or a company careers site). Best-effort: if the redirect can be resolved cheaply (HEAD request), do it. Otherwise treat as "URL not normalized; use fuzzy match instead."

When the same role is found across boards, keep the FIRST surface (don't overwrite the source tag) but log the additional sightings in the summary: "Cross-board confirmation: `{co}/{role}` seen on linkedin + aggregator + newsletter → high-signal."

### Step 0.3 — Coverage telemetry

Count distinct sender domains seen in the 7-day window across BOTH searches. After Step 0.2 + 0.2.5, report:

```
Module 0 — Gmail digest coverage (multi-source):
   📥 Senders detected: {N} (LinkedIn + aggregators + newsletters + ...)

   By source:
   - linkedin:   {Q1} job-alert emails → {R1} new queue rows (after dedup)
   - aggregator: {Q2} digest emails    → {R2} new queue rows (after dedup)
   - newsletter: {Q3} digest emails    → {R3} new queue rows (after dedup)
   - unknown:    {Q4} emails           → flagged for routing-table update

   LinkedIn-specific (other channels):
   - {M} DMs from digest
   - {P} invitations from digest
   - {S} viewer signals
   - {T} career-change signals
   - {U} application-status auto-updates

   Cross-board dedup: {D} roles suppressed (already in queue/tracker or duplicated across boards).
```

### Step 0.4 — Setup-gap flag

If `linkedin Q1 == 0` job alerts in 7d AND `.linkedin-notifications-configured` file is missing → surface the Step 0.0 LinkedIn setup prompt.

If `aggregator Q2 == 0` AND `newsletter Q3 == 0` in 7d AND `.job-boards-configured` file is missing → surface the external-job-boards setup prompt (subscribe to your chosen aggregator + newsletter boards; see appendix).

If `unknown Q4 > 0` → surface in summary: "New job-board sender(s) detected — update Module 0 routing table at `.claude/skill-modules/job-search-inbound.md` Step 0.2."

After Module 0, Chrome modules 1–4 only need to ENRICH (open thread for body, fetch profile for company) — they don't need to discover from scratch.

### External job boards — setup appendix

The L1 multi-source pipeline depends on these subscriptions + Gmail filters:

**Aggregator board** (broad role coverage)
- Sign up at your chosen aggregator; enable saved searches with a daily email digest, tuned to your target role + demonstrated domains (all US Remote / your metro).

**Curated newsletter job board** (role-curated)
- Sign up for a curated newsletter job board in your discipline; enable the weekly digest.

**Manual-scan boards** (no email/RSS — manual weekly scan)
- Bookmark any board without email alerts that you want to track.
- Add a recurring weekly todo in `${JOBSEARCH_DIR}/todos.md`: "Scan {board} listings; add aligned Tier 1/2 to queue.md."

**Gmail filters** (import once via Gmail Settings → Filters → Import filters):
- Maintain a filter file in a local scratch dir (e.g. `~/.cache/jobs-source-filters.xml`).
- One filter per board: each job-board sender → ALSO the unified `Jobs` label (in addition to any board-specific label).

After setup, `touch ${JOBSEARCH_DIR}/.job-boards-configured` to suppress the Step 0.4 prompt.

---

## Module 1 — Email (Gmail, non-LinkedIn — recruiter + warm-intro)

**Source:** your recruiter emails via Claude Code's Gmail integration — `https://mail.google.com/mail/u/0/`

**Step 1.1 — Search**

Navigate to Gmail search URL with the filter:

```
https://mail.google.com/mail/u/0/#search/(recruiter+OR+hiring+OR+opportunity+OR+role+OR+position+OR+"product+manager"+OR+PM+OR+intro+OR+referral+OR+interview)+newer_than:7d+-in:promotions+-in:social+-from:no-reply+-from:noreply+-from:notifications+-from:do-not-reply
```

Wait 3s for results to render.

**Step 1.2 — Scrape conversation list**

Use the proven `tr.zA` JS scrape pattern (Gmail's conversation row):

```javascript
const rows = Array.from(document.querySelectorAll('tr.zA')).slice(0, 30);
rows.map(r => ({
  sender: r.querySelector('.yX .yP, .yX .zF')?.getAttribute('email') || r.querySelector('.yX .yP, .yX .zF')?.textContent?.trim() || '',
  subject: r.querySelector('.y6 span span')?.textContent?.trim() || r.querySelector('.bog')?.textContent?.trim() || '',
  snippet: r.querySelector('.y2')?.textContent?.trim() || '',
  date: r.querySelector('.xW span')?.getAttribute('title') || r.querySelector('.xW span')?.textContent?.trim() || '',
  unread: r.classList.contains('zE')
}));
```

**Step 1.3 — Filter + enrich**

Per result:
- Skip if sender domain matches auto/no-reply patterns (no-reply@, mailer-daemon@, notifications@, do-not-reply@, alerts@, info@, etc.).
- Skip if already in `inbound.md` Active conversations (match by sender email + subject keyword) or `tracker.md` (match by company name).
- For surviving messages: open the thread (click row — Gmail honors synthetic clicks). Capture first 800 chars of body. Parse company + role mention if present.

**Step 1.4 — Triage**

Append to inbound.md Active conversations:

```
| {date} | recruiter email OR warm-intro email | {sender name} ({sender email}) | {subject summary} | {new|read|replied} | {tracker row link or n/a} | {1-line notes: role mentioned, key ask, etc.} |
```

Status detection: check Gmail thread for outbound from you → if the last message was from you, status = `replied`. Else `new` or `read` based on bold styling.

---

## Module 2 — LinkedIn DMs

**Source:** your LinkedIn DMs via Claude Code's Chrome integration — `https://www.linkedin.com/messaging/`

**Step 2.1 — Open + scrape thread list**

Navigate; wait 4s for the SPA to render. Then scrape:

```javascript
const items = Array.from(document.querySelectorAll('li.msg-conversation-listitem'));
items.filter(li => li.querySelector('.msg-conversation-card__participant-names')).map(li => ({
  name: li.querySelector('.msg-conversation-card__participant-names')?.textContent?.trim() || '',
  snippet: li.querySelector('.msg-conversation-card__message-snippet')?.textContent?.trim() || '',
  time: li.querySelector('time')?.textContent?.trim() || '',
  emberId: li.getAttribute('id') || ''
}));
```

Scroll the conversation list container (`.msg-conversations-container__conversations-list`) until thread timestamps go older than `<!-- last-mined-dms: -->` cutoff, or no new items load.

**Step 2.2 — Open each new thread (the click fix)**

LinkedIn's Ember.js handlers **reject synthetic clicks** (dispatchEvent doesn't fire navigation). Use this sequence:

1. Call `mcp__Claude_in_Chrome__find` with `query = "{Name} conversation in the message list"` → gets `ref_NN`.
2. Call `mcp__Claude_in_Chrome__computer` with `action = "scroll_to"` and `ref = "ref_NN"`.
3. Call `mcp__Claude_in_Chrome__computer` with `action = "left_click"` and `ref = "ref_NN"`.
4. Wait 2s.
5. Verify URL changed: if `location.href` no longer contains the previous thread's ID, click succeeded.

**Fallback 1 — Keyboard navigation:** LinkedIn messaging supports `j` (next thread) / `k` (prev thread). Use `mcp__Claude_in_Chrome__computer` with `action = "key"`, `text = "j"` and `tabId`. Loop to navigate to the target thread.

**Fallback 2 — Profile-name search:** if neither click nor keyboard works, search for the sender by name directly: `https://www.linkedin.com/search/results/people/?keywords=<URL-encoded-Name>`. Parse the first result for company + title.

**Step 2.3 — Per-thread enrichment**

For each opened thread:
- Read the participant's profile link from the thread header sidebar (more reliable than the conversation card).
- Get last 8 messages (existing JS pattern: `.msg-s-event-listitem` query).
- Determine `last_sender_was_you` from message body alignment / "You:" prefix.
- Apply the job-relevance heuristic: `job/role/hiring/intro/team/PM/product manager/opening/position/layoff/transition/referral/recruiter/opportunity/connect`.
- If not job-relevant → log to inbound.md Signals to mine as `type: post-comment, Mined? = skipped` and move on.
- If job-relevant: extract company + current title from profile (via Fallback 2 search URL, scrape `body.innerText` — proven to give clean structured text).

**Step 2.4 — Triage**

Append to inbound.md Active conversations (same schema as Module 1, with `Channel = LinkedIn DM`).

---

## Module 3 — LinkedIn profile viewers

**Source:** your LinkedIn profile views via Claude Code's Chrome integration — `https://www.linkedin.com/me/profile-views/`

**Premium status:** the full last-90-day viewer list is accessible if you have LinkedIn Premium Career. Last 7 days shown with names; anonymized viewers still appear as "{Role} at X" headlines. Without Premium, only a limited recent set is visible.

**Step 3.1 — Open + paginate the viewer list**

Navigate to `https://www.linkedin.com/me/profile-views/`; wait 4s for SPA render.

**Pagination loop:**

LinkedIn's viewer list is a virtualized scrollable container. The fix:

1. Find the scrollable container: try `section[class*="profile-views"]`, `main`, or walk up from the first `li.artdeco-list__item` until finding an element with `overflow: auto/scroll` AND `scrollHeight > clientHeight` (use the same pattern as the DM-list scroll discovery).
2. Loop:
   - Capture current viewer count.
   - Set `container.scrollTop = container.scrollHeight`.
   - Dispatch `scroll` event explicitly (`container.dispatchEvent(new Event('scroll', { bubbles: true }))`).
   - Wait 1.5s for new items to load.
   - Re-count.
3. Exit conditions (whichever fires first):
   - Count stable for 2 consecutive iterations (end of list).
   - **Cap: 50 viewers per run** (avoid runaway on a long viewer list; defer full backfill to a dedicated scraper).
   - Oldest visible viewer's "Viewed N days ago" exceeds `<!-- last-mined-viewers: -->` cutoff.

**Step 3.2 — Extract per-viewer data**

Prefer the rendered-text approach over CSS selectors (proven more stable; LinkedIn class names change frequently). After pagination, scrape `body.innerText` and regex-parse the pattern:

```
{Name} \n\n • {degree}\n\n{headline}\n\nViewed {when}\n\n{N} mutual connections
```

Or for anonymized viewers:
```
{headline-only — no name}\n\nViewed {when}
```

For named viewers, also try to extract their `/in/<slug>` URL from any nearby `a[href*="/in/"]` element.

**Step 3.3 — Filter**

- Skip anonymous / "private profile" viewers.
- Skip viewers at your current/former employer (ex-colleagues likely).
- Skip viewers with `Viewed {when}` older than `<!-- last-mined-viewers: -->`.
- Skip viewers already in inbound.md (any section).
- Skip viewers explicitly marked as `recruiter` for a company on the Anti-patterns list in priorities.md.

**Step 3.4 — Triage**

For each surviving viewer, append to inbound.md **Signals to mine** section:

```
| {when} | profile-view | {name} | {company from headline} | {url} | no | {1-line headline} |
```

Profile viewers are signals (one-shot), not conversations — they go in the Signals table, not Active conversations.

---

## Module 4 — LinkedIn invitations

**Source:** your LinkedIn invitations via Claude Code's Chrome integration — `https://www.linkedin.com/mynetwork/invitation-manager/`

**Step 4.1 — Open + paginate pending invitations**

Navigate to `https://www.linkedin.com/mynetwork/invitation-manager/`; wait 3s for SPA render.

The page header shows `All ({N})` — that's the total count. Goal: scrape until rendered items == N (or hit a cap).

**Pagination loop:**

1. Read the total count from the page (parse "All (N)" text from the header tabs).
2. Find the scrollable invitation container (walk up from the first `li[class*="invitation"]` or use `<main>` as fallback).
3. Loop:
   - Capture current rendered-invitation count.
   - Scroll container to `scrollHeight`.
   - Dispatch `scroll` event.
   - Wait 1.5s.
   - Re-count.
4. Exit when rendered count == total OR count stable for 2 iterations OR cap of 100 reached.

**Step 4.2 — Extract per-invitation data**

Prefer `body.innerText` regex parsing over CSS selectors. The pattern in the rendered text:

```
{Name}\n{Name}\n\n{headline}\n\n{mutual-connection-text or empty}\n\n{age e.g. "9 hours ago"}\n\nIgnore\nAccept\n\n{optional: Send a message to {Name}\nMessage}
```

For invitations with custom notes, the note appears between the headline and the mutual-connection-text.

**Step 4.3 — Cross-check Module 0 (dedup)**

Module 0 may have already pre-populated some invitation rows in `inbound.md` (from `invitations-noreply@linkedin.com` digest emails). For each invitation scraped here:
- If a matching row already exists in `inbound.md` Active conversations (match by name + status `new`): UPDATE it with the headline + mutual-connections data (Module 4 enriches what Module 0 announced).
- Otherwise: append as new row.

**Step 4.4 — Triage**

Append to inbound.md Active conversations:

```
| {today's date} | LinkedIn invitation | {name} ({headline}) | "{withNote or 'no note'}" | new | n/a | Pending accept/decline. Profile: {url} |
```

**Do NOT auto-accept.** You review.

---

## Module 5 — Aggregate unique companies + mine roles

Cross-channel: combine all surviving Module 1/2/3/4 senders. Build unique-companies set.

Filter:
- Skip your current/former employer (not a target).
- Skip companies on Anti-patterns "won't work for" list.
- Cross-reference warm-intros.md: existing → `(refresh)`, new → `(new)`.

WIP cap: **8 companies per run.** If >8, sort by Tier-1-likely match to `priorities.md` Current focus first.

**Per company — find roles:**

1. **Find company LinkedIn slug:** Try direct slug guess `linkedin.com/company/{lowercased-name}/jobs/`. If 404 or no jobs visible, fallback to company search: `https://www.linkedin.com/search/results/companies/?keywords=<name>` → get the first result's URL → navigate to `/jobs/` sub-page.

2. **Navigate + wait:** `linkedin.com/company/{slug}/jobs/?keywords=product%20manager`. Wait **5+ seconds** for the SPA to render.

3. **Inspect-first scrape (avoid selector staleness):**

```javascript
// Discover current LinkedIn job-card selectors fresh each run
const jobLinks = Array.from(document.querySelectorAll('a[href*="/jobs/view/"]'));
jobLinks.slice(0, 15).map(a => {
  const card = a.closest('li, [class*="job"], [class*="card"]');
  return {
    href: a.getAttribute('href')?.split('?')[0],
    text: card?.innerText?.replace(/\s+/g, ' ').trim().slice(0, 250) || a.textContent?.trim() || ''
  };
}).filter(j => j.href);
```

4. **Pre-filter by title** (in the scraped text):
   - Keep: contains `Senior|Staff|Principal|Lead|Director` + `Product` keyword.
   - Skip: `Associate|Junior|Intern|Engineering Manager|Designer` (unless followed by "Product Manager").

5. **Cap at 5 candidate roles per company.**

6. **Dedupe** against queue.md (by URL) + tracker.md (by company + title).

7. **For each surviving candidate**: fetch the JD page (navigate, scrape body text), apply priorities.md Tier rules.

**Fallback if company-jobs scrape returns empty:**
- Try jobs-search with company-name keyword: `linkedin.com/jobs/search/?keywords=<company>+product+manager&f_E=4%2C5%2C6&f_WT=2%2C3`.
- If still empty, log "Company X — no aligned roles surfaced" in summary; do not write a queue row.

---

## Module 6 — Write to queue.md / warm-intros.md / priorities.md

**queue.md:** append Tier 1/2/3 rows; re-sort by Rank desc. Tier 3 Skip rows must include the specific JD-criterion failure (so future runs don't re-discover).

**warm-intros.md:**
- New company → new section: `## {Company}`, mutuals scan (light, cap 10), Inbound-contact line.
- Refresh company → only add an Inbound-contact line; update `Last pulled` date.

**priorities.md Feedback log:** append a single row summarizing the run.

---

## Module 7 — High-priority reply drafting

**Identify candidates** from inbound.md Active conversations (post-update):

| Status | Aging | Real person? | Has clear ask/offer? | Draft? |
|---|---|---|---|---|
| `new` | any | yes | yes | ✅ draft a reply |
| `read` | >24h | yes | important (warm-intro, recruiter w/ role, closed-loop ref) | ✅ draft |
| `replied` | >5d | yes | awaiting their move | ✅ draft a nudge |
| `replied` | <5d | — | — | skip |
| `closed` / `converted` | — | — | — | skip |
| social-only / no clear ask | — | — | — | skip |

**Drafting rules:**
- Your voice. Reference `positioning.md` framing prompts for tone (concrete, structure-from-chaos, JTBD-rooted).
- Honor the resume authoring rules — no peer-quote endorsements in first-person bio surfaces (same applies to outreach). Lead with strategy + execution + named products.
- Concrete + specific: name the role, the company, the mutual context, the ask.
- Length: ≤120 words for DMs, ≤200 for emails.
- End with a clear ask (call slot, intro, info, etc.).
- LinkedIn DM constraint: 300 chars for connection-request notes; longer for already-connected DMs.

**Output file:** `${JOBSEARCH_DIR}/outreach/inbound-replies/{YYYY-MM-DD}.md`

Format per draft:

```markdown
## {Person Name} — {Company} ({Channel}, Status: {status})

**Context:** {1-line: what they said + how you have engaged so far}.
**Goal:** {what this draft should accomplish — accept intro, status check, nudge, etc.}.
**Send via:** {LinkedIn DM thread URL OR Gmail thread URL}.

---

{Draft body, in your voice.}
```

Save the file. You review + send manually. (Skill never auto-sends.)

---

## Module 8 — Update `last-mined-*` markers + summary

**Update inbound.md header** with today's date for every channel that was run:

```
<!-- last-mined-email: YYYY-MM-DD -->
<!-- last-mined-dms: YYYY-MM-DD -->
<!-- last-mined-viewers: YYYY-MM-DD -->
<!-- last-mined-invitations: YYYY-MM-DD -->
```

If a `--channel=X` flag was used, only update that channel's marker.

**Summary output:**

```
✅ Inbound run complete (Nth pass) — {timestamp}.

📧 Email: scanned {N}, new {M}, auto/no-reply filtered {K}, logged {L}
💬 DMs: threads {N}, new {M}, social-only skipped {K}, logged {L}
👀 Profile viewers: visible {N}, new at relevant companies {M}, logged as signals {L}
🤝 Invitations: pending {N}, logged {M}

🏢 Companies: {P new in warm-intros, Q refreshed}
🎯 Roles tiered into queue.md:
   - Tier 1: K
   - Tier 2: K
   - Tier 3 Skip (logged for dedup): K

✍️  Reply drafts: {N drafts at ${JOBSEARCH_DIR}/outreach/inbound-replies/{date}.md}
   - {Person}: {1-line reason} → review + send.
   - {Person}: {1-line reason} → review + send.

🔑 Suggested next actions:
   - Review drafted replies (~K min).
   - Star {N} Tier 1 roles in queue.md → /job-search draft.
   - {Any notable signals worth flagging — e.g. priority shift in patterns, anti-pattern hits.}

🗓 Next inbound run: re-invoke ~3 days from now (recommend Thu/Mon cadence).
```

---

## Edge cases

- **No new inbound across any channel:** report `_All channels clean since last-mined dates._`. Don't touch files. Update only the markers.
- **Single-channel rate limit (LinkedIn shows unusual-activity warning):** pause; report which step failed; suggest re-running with `--channel=<other>` flag for the channels not yet attempted.
- **A DMer's profile is private:** log to inbound.md as `Notes: profile not visible`. Skip enrichment.
- **A company has zero openings:** add summary line "Company X — no aligned roles open right now." Do not write a queue row.
- **DM is from a recruiter at an outside firm:** the recruiter's *company* is the recruiting firm, not the hiring company. If they mention a specific company they're recruiting for, treat THAT as the company of interest. Log in inbound.md but only mine that company in Module 5.
- **Sender already in tracker as active application:** log to inbound.md; flag in summary: "DM from {name} (existing application at {Co}) — may be useful for outreach."
- **Common-name ambiguity:** open the DM thread (with Module 2 click fix) to get the profile link from the thread header sidebar. If still ambiguous, log `company: unknown — manual review needed` and surface in summary.

---

## Don't do these

- Don't write rows to `tracker.md`. Only the draft flow or a direct converted-from-inbound trigger creates tracker rows. Recruiter inbound becomes a tracker row only if you explicitly confirm intent to pursue.
- Don't auto-send replies. Drafts file only.
- Don't skip the JD vet for Tier 1/2 candidates. Never score on title alone.
- Don't re-discover roles already in `queue.md` or `tracker.md`. Dedupe upfront.
- Don't process more than 8 companies per run. WIP discipline; the rest roll over via `last-mined-*` markers.
- Don't auto-accept LinkedIn invitations. You review.
- Don't include peer-quote endorsements in reply drafts.

---

## Final step — Field-notes trigger check

Before returning, run the canonical field-notes trigger procedure documented at `${JOBSEARCH_DIR}/field-notes.md` → "How modules invoke the trigger system".

In short: check the trigger conditions; if any fired clearly, pre-draft the entry, ask the user the 60-sec-pitch question, append (or log to Skipped pauses on `skip` reply). Single ask per run, max. Never blocks the main work — this is the very last step after the run summary is delivered.
