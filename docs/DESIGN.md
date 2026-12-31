# Baseline Ring design system

Everything the iPhone app draws comes from `BaselineRing/DesignSystem/`. The Watch app and the complication keep a small copy of the same colors (`BaselineRingWatch/Views/WatchTheme.swift`, `BaselineRingWidgets/ComplicationViews.swift`), because those targets can't see the phone's files.

To see every component in every state, open **Settings → Component gallery** in a Debug build, or launch the simulator with `--open-screen gallery`.

## Tokens (`Theme.swift`)

| Token | Light | Dark | Use |
| --- | --- | --- | --- |
| `canvas` | `#F2F5F1` | `#0A1512` | Screen background |
| `surface` | `#FFFFFF` | `#13221D` | Cards, list rows |
| `surfaceSunken` | `#E9EFEA` | `#1B2E27` | Ring and bar tracks, stat cells |
| `ink` / `inkSecondary` / `inkTertiary` | `#0F1F1A` / `#4C5F58` / `#7D8E87` | `#EDF5F0` / `#A2B7AE` / `#6F857C` | Text |
| `accent` | `#1C7550` | `#9AD9B4` | Links, icons, toggles |
| `forest` → `forestDeep`, `mint` | `#0E2A21` → `#0B3528`, `#B8E8C9` | same | Body Brief card (fixed in both modes) |

Status colors: In range green, Learning gray, Note blue, Outside amber, Far outside red, each with a light and a dark value. Scores use the same bands as the complication: 70 and up green, 50 to 69 amber, under 50 red. Activity load uses blue, because a higher load isn't "better".

Type: serif for headings (`display`, `title`, `section`), rounded with monospaced digits for numbers, monospaced caps with tracking for eyebrow labels. All styles are Dynamic Type text styles.

Spacing steps 4 / 8 / 12 / 16 / 20 / 24 / 32. Corner radii 22 (cards), 18 (tiles), 12 (controls), continuous curves.

## Components

| Component | File | Where it's used |
| --- | --- | --- |
| `ScoreRing` | Components.swift | Score tiles, score screen headers |
| `ScoreTile` | Components.swift | Today → Scores (Readiness, Sleep, Activity) |
| `BodyBriefCard` | BodyBriefCard.swift | Top of Today |
| `SignalBadge` | Components.swift | The four signals on the Body Brief card |
| `BodyFigure` | BodyFigure.swift | Body Brief card |
| `StatusPill`, `Pill` | Components.swift | Status and context labels everywhere |
| `NoticeBanner` | Components.swift | Old data, refresh errors, pattern change |
| `LinkCard` | Components.swift | Journal, activity load link |
| `ScoreHeader`, `ContributionList`, `ContributionRow` | InsightViews.swift, Components.swift | Readiness and Sleep screens |
| `RatioBar` | Components.swift | Activity screen |
| `StatGrid` | Components.swift | Signal screen |
| `MetricTrendChart` | MetricDetailView.swift | Signal screen |
| `AlertCard` | MetricDetailView.swift | Alerts screen, signal screen |
| `ChipLabel` | Components.swift | Journal quick tags |
| `IconTile`, `Eyebrow`, `SectionHeader`, `DisclaimerFooter` | Components.swift | Throughout |

Every screen has SwiftUI previews fed by `SampleSnapshots.swift` (off baseline, all clear, still learning, old data, first launch). Those snapshots are typed in by hand for illustration; they are not computed by `BaselineCore`.

## Portfolio screenshots

`scripts/portfolio-screenshots.sh` builds a Debug simulator copy, loads the example pattern and saves every screen in light and dark mode to `screenshots/`. The example pattern is synthetic, and the app labels it "Sample data".
