# GitHub Streak — Design Document

**Purpose:**
A tiny macOS application (host app + widget) that, after a one-time login, shows the user's **GitHub contribution streak** in the menu bar and provides a small WidgetKit UI with additional details (current streak, longest streak, last 7 days contributions). The app should be minimal in size, privacy-respecting, and fast.

---

## Quick summary (1-liner)

A lightweight macOS app + WidgetKit extension that fetches contribution calendar via GitHub GraphQL, computes streaks, caches results, shows a compact menubar item and a small widget for more detail.

---

## Table of contents

1. Goals & constraints
2. High-Level Architecture (HLD)
3. Component Diagram (Mermaid)
4. Data Flow Diagram (DFD) — mermaid
5. Sequence Diagram — mermaid
6. Low-Level Design (LLD)

   - Data models
   - API contract (GraphQL query)
   - Token & security
   - Caching & update strategy
   - Widget timeline & refresh
   - Error handling
   - Storage layout & file structure

7. UI layout sketches (text) + widget families
8. Implementation checklist / milestones
9. Non-functional requirements & testing notes

---

## 1. Goals & constraints

- Single macOS app binary + WidgetKit extension (small distribution size).
- One-time login using GitHub Personal Access Token (PAT) stored securely in Keychain (shared via App Group).
- Minimal privileges: only `read:user` + `repo` not required — GraphQL for public contributions works with basic token.
- Local caching; no external server required (keeps size small).
- Respect WidgetKit update budget and macOS background limits.
- Timezone: use **UTC** for GitHub contribution days; allow optional local-time correction in settings.

---

## 2. High-Level Architecture (HLD)

- **Host App (macOS)**

  - Installer/launcher, login UI to accept PAT or OAuth (optional).
  - Menubar item showing current streak (small number or icon + number).
  - Settings window (username, token entry, refresh interval, timezone toggle).
  - Shared data store (App Group + Keychain) to share cached contribution data with widget.

- **Widget Extension (WidgetKit + SwiftUI)**

  - Reads cached data from App Group container, shows more details: heatmap or last 7 days bar + longest streak.
  - Uses TimelineProvider to schedule background refresh; if expired, triggers host app fetch via App Group (if possible) or attempts its own fetch using Keychain token.

- **Network Layer**

  - Minimal GraphQL client (single query).
  - Rate-limit aware, exponential backoff + persistent caching.

- **Storage**

  - Keychain for PAT; App Group file (JSON) for cached contributions and metadata.

Mermaid Component diagram below.

```mermaid
componentDiagram
    component App as "macOS Host App"
    component Widget as "WidgetKit Extension"
    component Keychain as "Keychain (secure token)"
    component AppGroup as "App Group JSON cache"
    component GitHub as "GitHub GraphQL API"

    App -right-> Keychain : store/retrieve PAT
    App -right-> AppGroup : write cached contributions
    Widget -down-> AppGroup : read cached contributions
    Widget -right-> Keychain : (read PAT if allowed)
    App -left-> GitHub : GraphQL query
    Widget -left-> GitHub : GraphQL query (fallback)
```

---

## 3. Data Flow Diagram (DFD)

```mermaid
flowchart TD
  User[User]
  UI[Host App UI]
  Menu[Menu Bar Item]
  Widget[Widget]
  AppKeychain[Keychain]
  Cache[App Group Cache JSON]
  Network[GitHub GraphQL API]

  User --> UI
  UI --> AppKeychain
  UI --> Cache
  Menu --> Cache
  Widget --> Cache
  Cache -->|if stale| Network
  Menu -->|if stale| Network
  Network --> Cache
```

---

## 4. Sequence Diagram (login -> show menubar)

```mermaid
sequenceDiagram
  participant U as User
  participant A as App
  participant K as Keychain
  participant G as GitHub API
  participant C as AppGroup Cache
  U->>A: Open app, enter PAT (or OAuth)
  A->>K: Store PAT securely
  A->>G: GraphQL request(contributionCalendar)
  G-->>A: return weeks/days
  A->>C: write parsed cache (json)
  A->>Menu: update display (streak)
  Widget->>C: read cache
  Widget->>A: (optional) request refresh if cache stale
```

---

## 5. Low-Level Design (LLD)

### 5.1 Folder / File structure

```
GitHubStreak/                # Xcode workspace
 ├─ GitHubStreakApp/         # host macOS app
 │   ├─ AppDelegate.swift
 │   ├─ MenubarController.swift
 │   ├─ Auth/                # token entry & oauth helpers
 │   ├─ Network/             # GraphQL client
 │   ├─ Models/              # Contribution models
 │   ├─ Storage/             # Keychain + AppGroup writer
 │   └─ UI/                  # Settings window
 ├─ GitHubStreakWidget/     # WidgetKit extension
 │   ├─ Provider.swift
 │   ├─ StreakEntry.swift
 │   └─ Views.swift
 ├─ Shared/                 # shared models & helpers (App Group safe)
 │   └─ cache-schema.json
 └─ Info.plist
```

### 5.2 Data models (JSON cache)

```json
{
  "username": "sourav",
  "fetchedAt": "2025-09-21T10:00:00Z",
  "days": [
    {"date": "2024-09-22", "count": 0},
    {"date": "2024-09-23", "count": 3},
    ...
  ],
  "currentStreak": 5,
  "longestStreak": 120
}
```

Fields explained:

- `days`: chronological list of last N days (N = 365 recommended) with ISO `yyyy-MM-dd` dates.
- `fetchedAt`: UTC timestamp for cache freshness.
- `currentStreak` / `longestStreak`: computed values for quick reads by UI.

### 5.3 GraphQL API contract (single query)

Use GitHub GraphQL `contributionsCollection` / `contributionCalendar`.

```graphql
query ($login: String!, $from: DateTime!, $to: DateTime!) {
  user(login: $login) {
    contributionsCollection(from: $from, to: $to) {
      contributionCalendar {
        weeks {
          contributionDays {
            date
            contributionCount
          }
        }
      }
    }
  }
}
```

**Response parsing:** Flatten weeks -> days, sort ascending, store `days` array.

### 5.4 Token handling & security

- **Preferred:** User enters PAT into host app. Store PAT in macOS Keychain tied to App Group access.
- **Keychain access:** Widget extension cannot directly access Keychain in all cases; recommended flow:

  1. Host app stores PAT in Keychain.
  2. Host app uses App Group to store a truncated/hashed representation or a short-lived session token in App Group for widget to read.
  3. If widget needs to fetch directly, it can try to use the token retrieved from App Group (but avoid storing raw PAT in App Group if concerned).

- **Alternative:** Use OAuth flow with a tiny external server (increases size and complexity — avoid if you want tiny app).

**Important:** Never embed PAT in the app binary or source.

### 5.5 Caching & update strategy

- Cache TTL default: **1 hour** for menubar; widget refresh at **midnight UTC + 10 minutes** to reflect daily contributions.
- On app open or user-triggered refresh: force fetch if `fetchedAt` older than 1 hour.
- Background fetch policy (widget): Widget's TimelineProvider should schedule `.after(nextMidnight)` and optionally `.at(Date().addingTimeInterval(3600))` for hourly updates depending on energy budget.

### 5.6 Streak computation (algorithm)

- Input: array `days` sorted ascending, each `date` is YYYY-MM-DD UTC, and `count` integer.
- Steps:

  1. Determine "today" in UTC (or user-specified timezone if toggled).
  2. Starting from `today` entry, walk backwards daily: add 1 for each day with `count > 0` until you hit a day with `count == 0`. That result is `currentStreak`.
  3. To compute `longestStreak`, iterate and count contiguous blocks of `count > 0`, keep max.

Edge cases: missing days in calendar — treat missing as `count = 0`.

### 5.7 Widget timeline & fallback fetch

- Widget reads cache. If cache stale (> 2 hours) do:

  - Attempt fetch using Keychain/AppGroup token.
  - If no token available or fetch fails, show cached UI with "stale" indicator.

- Timeline entries: provide entry for now and schedule next update at next midnight + small buffer. For small widgets that need hourly updates, schedule hourly limited by WidgetKit budget.

### 5.8 Error handling & UX

- Menubar: show `—` or `?` if offline or token invalid; clicking opens settings where user can re-enter token. Provide an explicit "Refresh" action.
- Widget: show cached values; if very stale, show faded text and an info icon.
- Log failures to console; surface user-friendly messages only in settings.

### 5.9 Metrics and permission

- No analytics by default. If you add telemetry, require explicit opt-in.

---

## 6. UI layout (compact)

### Menubar item

- Icon: GitHub/octocat small mono stroke or simple flame/streak glyph (avoid trademark issues — use custom minimal icon).
- Text: `🔥 7` or `7` with tooltip: `Current streak: 7 • Longest: 120 • Last updated: 2025-09-21 10:00 UTC`.
- Menu items: `Open Dashboard`, `Refresh now`, `Settings`, `Quit`.

### Settings window

- Fields: `GitHub username` (optional), `Personal Access Token` (secure), `Timezone preference [UTC/local]`, `Refresh interval`, `Show contributions heatmap in widget [toggle]`.

### Widget (small / medium)

- **Small**: Big number (current streak) + small label `day(s)` and tiny spark icon.
- **Medium**: Left: 3-line stats (Current, Longest, Total last 7 days), Right: compact 7-day sparkbar or 7-column mini-heatmap.

---

## 7. Implementation checklist / milestones

1. Create Xcode macOS app + Widget extension targets. Add App Group capability and Keychain entitlements.
2. Implement Keychain helper and App Group JSON writer/reader.
3. Implement GraphQL client & test query with a dev token.
4. Implement parsing + streak computation + cache write.
5. Build menubar controller + minimal UI.
6. Build Widget timeline provider that reads cache.
7. Polish UX, handle token errors, add settings.
8. Test background updates, energy usage, and App Store sandbox build.

---

## 8. Non-functional & testing

- **Size target:** keep dependencies minimal; use `URLSession` for networking; avoid heavy 3rd-party libs. Aim for < 10 MB.
- **Privacy:** do not send data to third-party servers.
- **Testing:** unit tests for streak algorithm (edge cases), integration test mocking GraphQL responses, widget preview tests in Xcode.
- **CI:** build via GitHub Actions with Xcode convenience image.

---

## 9. Mermaid quick references (copy into markdown diagrams)

### DFD (already above)

### Component (already above)

### Sequence (already above)

---

## 10. Appendix — Small code pseudops

- Streak compute pseudo: `for d in days.reversed(): if d.count>0 and (is contiguous) streak++ else break`.
- Cache format: stable JSON with `fetchedAt`.

---

### Final notes / tradeoffs

- **No server approach**: smallest size & simplest privacy model, but widget may be limited in direct Keychain access; use App Group cache pattern.
- **Server proxy approach**: increases battery and distribution complexity but simplifies token management and avoids storing PAT on device.

---

_If you'd like, I can now generate:_

- A clean, single-file `README.md` (this doc trimmed further) OR
- A ready-to-import Xcode project skeleton with the host app + widget (Swift files and Info.plist) — pick one.
