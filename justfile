# primaviz development commands

# Default: show available recipes
default:
    @just --list

# Compile the demo
demo:
    typst compile --root . examples/demo.typ

# Compile the showcase
showcase:
    typst compile --root . examples/showcase.typ

# Compile all per-chart demos
demos:
    #!/usr/bin/env bash
    for f in examples/demos/demo-*.typ; do
        typst compile --root . "$f" || exit 1
    done
    echo "Compiled $(ls examples/demos/demo-*.typ | wc -l) demos"

# Watch demo for live reload
watch:
    typst watch --root . examples/demo.typ

# Watch showcase for live reload
watch-showcase:
    typst watch --root . examples/showcase.typ

# Watch a specific per-chart demo (e.g., just watch-demo bar)
watch-demo name:
    typst watch --root . examples/demos/demo-{{name}}.typ

# Run all compilation tests
test:
    typst compile --root . tests/test-all.typ

# Compile each case of tests/errors.typ; every case has to fail with its expected message
test-errors:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
    # `typst query` prints a JSON array of "key|fragment" strings; the fragments hold no quotes
    typst query --root . --input case=list tests/errors.typ "<case>" --field value >"$work/list" 2>"$work/list.log" \
        || { cat "$work/list.log"; exit 1; }
    n=0; failed=0
    while IFS='|' read -r key fragment; do
        [ -n "$key" ] || continue
        n=$((n + 1))
        if typst compile --root . --input "case=$key" tests/errors.typ "$work/out.pdf" 2>"$work/err.log"; then
            echo "FAIL $key: the compile succeeded"
            failed=$((failed + 1))
        elif ! grep -qF -- "$fragment" "$work/err.log"; then
            echo "FAIL $key: the error does not contain: $fragment"
            head -n 3 "$work/err.log"
            failed=$((failed + 1))
        fi
    done < <(grep -o '"[^"]*"' "$work/list" | tr -d '"')
    if [ "$n" -eq 0 ]; then echo "ERROR: no cases found in tests/errors.typ"; exit 1; fi
    if [ "$failed" -ne 0 ]; then echo "$failed of $n error cases failed"; exit 1; fi
    echo "All $n error cases fail with their expected message"

# Regenerate all screenshots from demos and showcase
screenshots:
    #!/usr/bin/env bash
    mkdir -p screenshots/demo screenshots/showcase
    rm -f screenshots/demo/*.png screenshots/showcase/*.png
    for f in examples/demos/demo-*.typ; do
        base=$(basename "$f" .typ)
        typst compile --root . "$f" "screenshots/demo/${base}-{0p}.png" || exit 1
    done
    typst compile --root . examples/showcase.typ "screenshots/showcase/showcase-{0p}.png"
    optipng -o2 -quiet screenshots/demo/*.png screenshots/showcase/*.png || echo "optipng not found, skipping optimization"
    echo "Generated $(ls screenshots/demo/*.png screenshots/showcase/*.png | wc -l) screenshots"

# Check that the doc comments of the public chart functions match their signatures (names and types)
check-docs:
    python3 scripts/check-docs.py

# Compile demo + demos + showcase + tests, run the error cases and check the doc comments (what CI runs)
check: demo demos showcase test test-errors check-docs
    @echo "All checks passed"

# Full build: compile everything, regenerate screenshots
build: check screenshots
    @echo "Build complete — all artifacts up to date"

# Build everything, stage screenshots, commit if dirty, push
push: build
    #!/usr/bin/env bash
    set -e
    git add screenshots/
    if ! git diff --cached --quiet; then
        git commit -m "Regenerate screenshots"
    fi
    # Check only tracked files (build generates untracked PDFs)
    if git diff --name-only HEAD | grep -qv '\.pdf$'; then
        echo "ERROR: uncommitted tracked changes remain — commit before pushing"
        git diff --name-only HEAD | grep -v '\.pdf$'
        exit 1
    fi
    git push
    echo "Pushed $(git rev-parse --abbrev-ref HEAD) to origin"

# Open the demo PDF
open: demo
    xdg-open examples/demo.pdf 2>/dev/null || open examples/demo.pdf

# Watch and open demo
dev:
    typst watch --root . examples/demo.typ &
    sleep 1
    xdg-open examples/demo.pdf 2>/dev/null || open examples/demo.pdf

# Convert JSON data to chart-ready format (e.g., just convert data.json simple --pretty)
convert *args:
    python3 scripts/convert-data.py {{args}}

# Extract theme from CSS file (e.g., just extract-theme src/index.css --name shadcn)
extract-theme *args:
    uv run scripts/extract-theme.py {{args}}

# Extract theme from CSS file using Bun/TS (e.g., just extract-theme-ts src/index.css --name shadcn)
extract-theme-ts *args:
    bun run scripts/extract-theme.ts {{args}}

# Compile a single demo by name (e.g., just compile-demo pie)
compile-demo name:
    typst compile --root . examples/demos/demo-{{name}}.typ

# Diff screenshots against last commit (requires git)
diff-screenshots:
    @git diff --stat HEAD -- screenshots/ || echo "No screenshot changes"

# Render the demos, the showcase and the stress tests to SVG (bundled fonts only) and
# write one sha256 per page to OUT.sha256
render-hashes out:
    #!/usr/bin/env bash
    set -euo pipefail
    rm -rf "{{out}}" && mkdir -p "{{out}}"
    for f in examples/demo.typ examples/showcase.typ examples/demos/demo-*.typ tests/stress-*.typ; do
        n=$(basename "$f" .typ); mkdir -p "{{out}}/$n"
        typst compile --root . --ignore-system-fonts "$f" "{{out}}/$n/{0p}.svg"
    done
    (cd "{{out}}" && find . -name '*.svg' | LC_ALL=C sort | xargs sha256sum) > "{{out}}.sha256"
    echo "$(wc -l < "{{out}}.sha256") pages hashed with $(typst --version)"

# Check that every rendered page matches tests/render-baseline.sha256. A refactor that
# keeps output identical passes; an intended change to a chart fails until `render-update`
render-check:
    #!/usr/bin/env bash
    set -euo pipefail
    if [ "$(typst --version)" != "$(cat tests/render-baseline.version)" ]; then
        echo "note: baseline made with $(cat tests/render-baseline.version), running $(typst --version)"
    fi
    just --justfile "{{justfile()}}" render-hashes /tmp/primaviz-render
    diff -u tests/render-baseline.sha256 /tmp/primaviz-render.sha256 && echo "render: all pages identical"

# Store the current rendering as the baseline for render-check
render-update:
    #!/usr/bin/env bash
    set -euo pipefail
    just --justfile "{{justfile()}}" render-hashes /tmp/primaviz-render
    cp /tmp/primaviz-render.sha256 tests/render-baseline.sha256
    typst --version > tests/render-baseline.version

# Remove the PDFs that demo, demos, showcase, test and the watch recipes write
clean:
    rm -f examples/*.pdf examples/demos/*.pdf tests/*.pdf

# Remove the PDFs and the screenshots (for full regeneration)
clean-all: clean
    rm -f screenshots/demo/*.png screenshots/showcase/*.png

# Full release prep: build everything, verify README screenshots, verify clean
release: build
    #!/usr/bin/env bash
    set -e
    # Verify all README screenshot references point to existing files
    broken=0
    while IFS= read -r img; do
        if [ ! -f "$img" ]; then
            echo "ERROR: README references missing screenshot: $img"
            broken=1
        fi
    done < <(grep -oP '!\[.*?\]\(\K[^)]+\.png' README.md)
    if [ "$broken" -ne 0 ]; then
        echo "Fix README screenshot paths before releasing"
        exit 1
    fi
    echo "Release artifacts ready — all README screenshots verified"

# Show project stats
stats:
    @echo "Chart modules:    $(ls src/charts/*.typ | wc -l)"
    @echo "Primitive modules: $(ls src/primitives/*.typ | wc -l)"
    @echo "Total .typ files:  $(find src/ -name '*.typ' | wc -l)"
    @echo "Demo files:        $(ls examples/demos/demo-*.typ | wc -l)"
    @echo "Test files:        $(ls tests/test-*.typ | wc -l)"
    @echo "Screenshots:       $(ls screenshots/demo/*.png screenshots/showcase/*.png 2>/dev/null | wc -l)"
    @echo "Data files:        $(ls data/*.json 2>/dev/null | wc -l)"
    @echo "Scripts:           $(ls scripts/*.py scripts/*.ts 2>/dev/null | wc -l)"
