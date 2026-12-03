# UI Design, Craft & BI Visualization Invariants (On-Demand Reference)

> Read on demand whenever creating or auditing frontend pages, dashboards, or components.

## 1. Design-First & Sourcing Gates
1. **Stitch Design-First (`stitch`)**: Design new pages/layouts via `@google/stitch` before writing React/Next.js/HTML/CSS; verify parity via `stitch sync` / `stitch audit`.
2. **5-Source Exclusive UI (`five-source-frontend`)**: Source components, animations, and micro-interactions from `21st.dev`, `ui.aceternity.com`, `reactbits.dev`, `uiverse.io`, and `godly.design` (via `ui-registry` when available) + run a Harmonization Pass.
3. **Reference Baselines**: Match patterns in `~/security_repos/next-shadcn-admin-dashboard` and `~/security_repos/shadcndashboard` when present.

## 2. Quantitative Aesthetics, No-Slop & Anti-CLS
- **60-30-10 Spatial Rhythm**: Tight inside cards (`gap-2`/`p-3`), medium between components (`gap-4`/`p-5`), generous between sections (`gap-6` to `gap-12`).
- **Color Harmony**: No pure `#000000` borders/backgrounds (`border-border/40`, `bg-background`). Accent <=10% viewport. Tinted badges (`bg-emerald-500/10 text-emerald-700 dark:text-emerald-300`).
- **Nested Border Radius**: Outer `rounded-xl` (12px max) -> Inner `rounded-md` (6-10px max). Shadows <= `shadow-sm` (`0 2px 8px rgba(0,0,0,0.08)`).
- **Asymmetric 70/30 Focus & Unified Hairline Grids**: `overflow-hidden rounded-xl bg-card ring-1 ring-foreground/10` with `border-foreground/10`.
- **Sidebar & Forms**: Fixed 240-260px solid neutral sidebar (`border-r border-border/40`). Labels strictly ABOVE inputs. Max 3 typography scale tiers per viewport.
- **Hero & Copy**: Hero fits within `100dvh` (`pt-24` max, headline <=2 lines, subtext <=20 words, max 1 eyebrow per 3 sections, single CTA label per intent, 1-3 words per button).
- **Zero Phantom UI (`functional-ui-locking`)**: Every button, input, and filter must bind active state & handler (URL search params for BI filters). No empty `onClick={() => {}}`.
- **Anti-CLS & Assets**: Fixed `min-h-*` / aspect-ratio containers + `<Skeleton />` wrappers; no fake placeholders (`via.placeholder.com`, `placehold.co`, `/placeholder.svg`).
- **Zero Raw Emojis & Em-Dashes**: Use tree-shaken `lucide-react` icons (`h-4 w-4` rows/buttons, `h-5 w-5` nav, `h-6 w-6` headers); zero `—` / `–` in UI copy; zero `คำไทย (English)` parenthetical labels (`locales/th.json` & `locales/en.json`).
- **Motion (`motion-framer`)**: Restrained 100-200ms opacity/bg transitions on basic UI; spring physics (`stiffness: 300, damping: 25`, `whileHover={{ scale: 1.02 }}`, `whileTap={{ scale: 0.98 }}`) with `useReducedMotion()`.

## 3. BI Chart Selection (`bi-chart-selection`) & 8 Enterprise Elements
- Match archetype (*Executive*, *Operational*, *Analytical*, *Comparative*): Line (>=7 continuous pts, <=5 lines), Column (<=6 discrete periods), Horizontal Bar (>=7 items), Donut (<=4 slices), Treemap (>4 categories), Funnel/Sankey (conversion), Histogram/Box Plot (distribution), Scatter (correlation), Sparkline KPI.
- Backend pre-aggregation (`SUM`/`AVG`/`COUNT`) + 3-tier ETL (Ingestion -> Transformation -> Visualization) + `<Skeleton />` / `<EmptyState />` / ErrorBoundary.
- **Visual Verification**: Screenshot rendered UI at `1440px` desktop and `375px` mobile via `playwright`/`puppeteer` when available.
