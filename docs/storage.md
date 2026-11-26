# Storage Layout

Where personal data lives: the laptop, iCloud Drive, Google Drive and the external HDD.
Only folders we create are listed. System folders (Desktop, Documents, …) and folders made by
apps (Google Drive's own links, Gemini Gems, …) are out of scope.

---

## Roles

- Laptop `~/@*`: active data and git projects.
- iCloud Drive: live notes in Markdown. Apple devices, works offline.
- Google Drive: documents, identity, finance, assets, library, password vault.
  Mirror mode, so there is a full local copy in `~/My Drive`.
- External HDD ("Sage HDD"): a copy of the laptop (`@Mac-backup`) plus old data that lives only there.

---

## Laptop

```text
~
├── .dotfiles
├── @Archive        closed cases, one folder per case
├── @Cloud
│   ├── iCloud      -> ~/Library/Mobile Documents/com~apple~CloudDocs
│   │   ├── @Focus
│   │   ├── @Notes
│   │   ├── @Projects     notes and docs only, code lives in git
│   │   └── @Tmp
│   └── GoogleDrive -> ~/My Drive
│       ├── __identity    IDs, residence, civil documents
│       ├── @Access       KeePass vault
│       ├── @Assets       images, avatars
│       ├── @Docs
│       ├── @Finance      income, PIT/ZUS, stocks, invoices
│       ├── @Library      books, manuals
│       └── @Tmp
├── @Media          own video and content projects
├── @Memories       current photos and videos
├── @Personal       hobbies, learning, children
├── @Projects       git repos as <host>/<owner>/<repo>
│   ├── _archive    old projects, not in git
│   └── _playground
├── @Tmp            scratch, safe to empty
├── @Vault          long-lived sensitive records (property, family)
└── @Work           active work projects
```

Google Drive (Mirror mode) keeps its real folder in `~/My Drive` and creates its own links
(`~/Google Drive`, the Finder sidebar entry). Don't change them; only `~/@Cloud/GoogleDrive` is ours.

---

## External HDD

```text
Sage HDD
├── .backup-target          marker, backup-hdd refuses to run without it
├── @Mac-backup             latest copy of the laptop, written ONLY by backup-hdd
│   ├── @Archive  @Media  @Memories  @Personal  @Projects  @Vault  @Work
│   └── @Cloud/GoogleDrive  <- only @Access, @Finance, @Library from ~/My Drive
├── @Mac-backup-prev        the copy before it (one previous state, complete)
├── @Media_archive          HDD only: music, movies, audiobooks, kids audio/video
├── @Memories_archive       HDD only: older years
├── @Personal_archive       HDD only
├── __Hanna                 HDD only
└── __windows               HDD only
```

Rules:

- `@Mac-backup` and `@Mac-backup-prev` are copies of the laptop. Never edit them by hand. Paths match `~`, so a restore is a plain copy back.
- Each `backup-hdd` run makes a fresh full copy, then rotates: new -> `@Mac-backup`, old `@Mac-backup` -> `@Mac-backup-prev`, the older one is removed.
  If a run fails, `@Mac-backup-incomplete` is left and both copies stay untouched.
- `@..._archive` and `__...` exist only on the HDD (one copy). Edit them by hand.
- Cloud drives are copied only in part: the important Google Drive folders. The rest lives in the cloud.
- Git repos are not copied: the remote is their backup. Push often.
- Not copied: `node_modules`, `.next`, `dist`, `.cache`, macOS junk files.

---

## Routine

- Every few months: connect the HDD, run `backup-hdd -n` (what changed since the last backup), then `backup-hdd`.
  See [rsync.md](tldr/rsync.md).
- When a period is closed (e.g. a finished year of photos): move it from the laptop to the
  HDD-only folder (`Sage HDD/@Memories_archive`), then remove it from the laptop.

---

## Naming

- `@` marks a top-level user folder. A `_` or `__` prefix pins a folder to the top.
- Date prefix: `YYYY-topic` when the month does not matter, `YYYYMM-topic` when it does.
  Both sort in time order (`2026-x` comes before `202602-x`).

---

## Setup

```bash
mkdir -p ~/@Cloud
ln -sn ~/Library/Mobile\ Documents/com~apple~CloudDocs ~/@Cloud/iCloud
ln -sfn ~/My\ Drive ~/@Cloud/GoogleDrive
```
