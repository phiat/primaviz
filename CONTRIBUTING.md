# Contributing to Primaviz

Thanks for your interest in contributing! This document covers the local dev setup, project layout, and helper scripts that aren't shipped with the published package.

## Development

Dev commands via [just](https://github.com/casey/just):

```bash
just demos            # Compile all per-chart demos
just demo             # Compile the comprehensive demo
just showcase         # Compile the showcase
just compile-demo bar # Compile one per-chart demo (e.g., bar, pie, scatter)
just watch            # Live-reload during development
just watch-demo bar   # Watch a specific demo (e.g., bar, pie, scatter)
just watch-showcase   # Watch the showcase
just test             # Run all compilation tests (tests/test-all.typ)
just test-errors      # Compile every case in tests/errors.typ; each has to fail with its expected message
just check-docs       # Check that the /// parameter lists of the public charts match their signatures and default values
just check            # What CI runs: demo + demos + showcase + test + test-errors + check-docs
just render-check     # Compare every demo, showcase and stress page with tests/render-baseline.sha256
just render-update    # Store the current rendering as the new baseline (after an intended change)
just render-hashes out # Render the same pages to SVG and write one sha256 per page to out.sha256
just screenshots      # Regenerate screenshots (screenshots/demo/ + screenshots/showcase/)
just diff-screenshots # Show how the screenshots differ from the last commit (git diff --stat)
just build            # check + screenshots
just push             # build, commit regenerated screenshots, then git push
just open             # Compile and open the demo PDF
just dev              # Watch with live-reload and open PDF
just clean            # Remove the PDFs that the compile and watch recipes write
just clean-all        # clean, and remove the PNGs in screenshots/demo/ and screenshots/showcase/
just release          # build, then check that every screenshot README.md refers to exists
just convert data.json simple --pretty  # Reshape a JSON file for a chart (scripts/convert-data.py)
just extract-theme    # Extract CSS tokens → JSON theme via Python (e.g., just extract-theme src/index.css)
just extract-theme-ts # Extract CSS tokens → JSON theme via Bun/TS (same options)
just stats            # Show project stats
```

CI (`.github/workflows/ci.yml`) runs `just check` on Typst 0.13.0, the compiler version in `typst.toml`, and on Typst 0.15.1. The 0.15.1 job also runs `just render-check`, because `tests/render-baseline.sha256` was made with 0.15.1.

`tests/errors.typ` holds one case per input rule that stops a compile with an error message. Typst cannot catch an assertion, so `just test-errors` compiles each case in its own process with `--input case=<key>`. To add a case, add a `key: (closure, message fragment)` entry to the `cases` dictionary.

Issue tracking with [beads](https://github.com/steveyegge/beads).

## Project Structure

```text
primaviz/
  src/
    lib.typ                  # Public entrypoint — re-exports everything
    theme.typ                # Theme system and preset themes
    util.typ                 # Shared utilities (colour ramps, WCAG contrast-text and legible, number formatting, nice ticks)
    validate.typ             # Input validation helpers
    data.typ                 # load-simple, load-series, load-scatter, load-bubble, load-hierarchy: reshape parsed JSON into chart data
    charts/                  # One module per chart family
      bar.typ                # bar, horizontal, grouped, stacked, grouped-stacked
      line.typ               # line, multi-line
      dual-axis.typ          # dual Y-axis
      area.typ               # area, stacked-area
      pie.typ                # pie, donut
      radar.typ              # spider/radar chart
      scatter.typ            # scatter, multi-scatter, bubble, multi-bubble
      gauge.typ              # gauge, progress-bar, circular-progress, progress-bars
      rings.typ              # ring-progress (fitness rings)
      heatmap.typ            # heatmap, calendar-heatmap, correlation-matrix
      sparkline.typ          # sparkline, sparkbar, sparkdot
      waterfall.typ          # bridge/waterfall chart
      funnel.typ             # conversion funnel
      boxplot.typ            # box-and-whisker plot
      histogram.typ          # auto-binned frequency distribution
      treemap.typ            # nested rectangles
      lollipop.typ           # lollipop, horizontal-lollipop
      sankey.typ             # flow diagram
      bullet.typ             # bullet-chart, bullet-charts
      slope.typ              # two-period comparison
      diverging.typ          # left/right diverging bars
      gantt.typ              # project timeline
      waffle.typ             # proportional grid
      bump.typ               # ranking chart
      dumbbell.typ           # before/after comparison
      radial-bar.typ         # circular bars
      sunburst.typ           # multi-level hierarchical pie
      metric.typ             # metric-card, metric-row
      dashboard.typ          # card, compact-table, alert, badge, separator, dashboard-layout
      violin.typ             # kernel density estimation
      timeline.typ           # vertical event timeline
      parliament.typ         # semicircle seat chart
      chord.typ              # circular flow diagram
      wordcloud.typ          # spiral-placement word cloud
    primitives/              # Low-level drawing helpers; a fix here lands in every chart that uses it
      frame.typ              # cartesian-frame: measured margins, ticks, grid, axis titles, annotations (every cartesian chart)
      axes.typ               # value/category axis specs, tick selection, category label policy, scales
      annotations.typ        # reference lines, bands, labels, content (spread apart, never overlapping)
      rows.typ               # row-layout, draw-x-axis, end labels: label column + value axis of horizontal charts
      row-chart.typ          # scaffold of horizontal-bar-chart / horizontal-lollipop-chart
      matrix.typ             # row/column-labelled grids (heatmap family)
      container.typ          # chart container: measures its own title, subtitle and legend
      legend.typ             # horizontal / vertical / gradient / size legends, series-legend (pin their own type size)
      title.typ              # title rendering
      fonts.typ              # text measuring, size fitting (fit-font-size, fit-text-size), label stride, spread-labels (the one 1-D label spreader)
      sizing.typ             # resolve-size (rows: true grows with the row count), page-grid
      layout.typ             # re-export hub for sizing.typ + fonts.typ
      paths.typ              # polylines with round joins, place-dot, marker-inset
      polar.typ              # wedges, arc bands, polar points
      polar-labels.typ       # wedge-label fitting, outside labels with leaders
      radial.typ             # side legend (multi-column), width split for the radial charts
      status.typ             # semantic colours of the dashboard pieces
  examples/
    demos/                   # Per-chart demo files (21 files, 2×2 grids)
      demo-bar.typ           # bar-chart, horizontal-bar-chart
      demo-bar-multi.typ     # grouped-bar, stacked-bar
      demo-bar-advanced.typ  # grouped-stacked, diverging
      demo-line.typ          # line-chart, multi-line-chart
      demo-area.typ          # area-chart, stacked-area-chart
      demo-dual-axis.typ     # dual-axis-chart (4 themes)
      demo-pie.typ           # pie-chart, donut
      demo-radar.typ         # radar-chart (4 variants)
      demo-scatter.typ       # scatter, multi-scatter, bubble
      demo-gauge.typ         # gauge, progress-bar, circular-progress
      demo-heatmap.typ       # heatmap, calendar-heatmap, correlation-matrix
      demo-statistical.typ   # histogram, box-plot, violin, waterfall
      demo-comparison.typ    # slope, dumbbell, lollipop, bullet
      demo-flow.typ          # sankey, gantt, timeline, chord
      demo-misc.typ          # waffle, parliament, radial-bar, sunburst
      demo-dashboard.typ     # metric-row, word-cloud, sparklines, progress-bars
      demo-rings.typ         # ring-progress, treemap
      demo-bump.typ          # bump-chart, funnel-chart
      demo-themes.typ        # theme comparison (all 7 presets + with-theme)
      demo-scaling.typ       # φ-scaling from base-size/base-gap seeds
      demo-annotations.typ   # content, point, errorbar, rect overlays; native errors + outliers
    showcase.typ             # 8-page compact showcase (dark theme)
    demo.typ                 # Comprehensive demo with JSON data loading
    demo-data.typ            # Loads the five JSON datasets in data/ for the demo, showcase and demos
  data/                      # Sample JSON data files (sales, codebase, league, rpg, words)
  tests/
    test-all.typ             # Includes every test-*.typ and stress-*.typ file (just test)
    test-*.typ               # One file per chart family or helper; each compiles on its own
    stress-*.typ             # Visual stress sheets: cartesian, linear-grid, radial, spread
    errors.typ               # Error-path cases, one compile per case (just test-errors)
    data.typ                 # Shared test data
    render-baseline.sha256   # sha256 of every rendered page (just render-check)
    render-baseline.version  # Typst version that made render-baseline.sha256
  screenshots/
    demo/                    # Per-chart demo screenshots (demo-*.png)
    showcase/                # Showcase page screenshots (showcase-*.png)
  scripts/
    extract-theme.py         # CSS → primaviz theme extractor (uv script, zero-install, coloraide)
    extract-theme.ts         # CSS → primaviz theme extractor (bun script, culori)
    convert-data.py          # JSON → simple, series, scatter, bubble or hierarchy data (just convert)
  .github/workflows/ci.yml   # CI: just check on Typst 0.13.0 and 0.15.1, just render-check on 0.15.1
  justfile                   # Common dev commands
```

## Extracting themes from CSS

The repo includes two scripts for converting CSS design tokens into primaviz theme files (both `.typ` and `.json`). They parse CSS custom properties from `:root` and dark-mode blocks, convert colors (oklch, hsl, rgb, hex) to hex with alpha blending, and map `--chart-1`..N to a palette array and semantic properties (`--foreground`, `--background`, `--border`, `--radius`, etc.) to primaviz theme keys.

> ⚠️ **Security note:** These scripts are not part of the published Typst package and pull third-party dependencies (`coloraide` / `culori`). Read the source before running them on untrusted input.

**Python** ([`scripts/extract-theme.py`](https://github.com/phiat/primaviz/blob/main/scripts/extract-theme.py)) — the most sophisticated tool in the repo. Uses `uv run` for zero-install execution (dependencies are declared inline). Powered by `coloraide` for color space conversion:

```bash
just extract-theme src/index.css                          # default: outputs typst + json to ./typst/
just extract-theme styles.css --name shadcn --format json  # json only, custom name
just extract-theme globals.css --dark-selector '[data-theme="dark"]'
```

**TypeScript** ([`scripts/extract-theme.ts`](https://github.com/phiat/primaviz/blob/main/scripts/extract-theme.ts)) — equivalent functionality using Bun and `culori`. Extracts additional semantic tokens (card, accent, destructive, etc.) in an `all` field:

```bash
just extract-theme-ts src/index.css
just extract-theme-ts styles.css --name shadcn --format typst
```

Both scripts accept the same flags: `--out-dir`, `--format` (typst/json/both), `--name`, and `--dark-selector`. Run either with `--help` for full usage.
