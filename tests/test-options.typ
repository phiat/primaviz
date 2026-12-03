// test-options.typ — Option combos: show-values, density, etc.

#import "../src/lib.typ": *
#import "data.typ": simple-data, multi-data

#set page(margin: 0.5cm)

= Option Combinations

== Bar chart options
#bar-chart(simple-data, width: 250pt, height: 150pt, show-values: true, title: "values", theme: (show-grid: true))
#bar-chart(simple-data, width: 250pt, height: 150pt, show-values: false, title: "no values, no grid")

== Line chart options
#line-chart(simple-data, width: 250pt, height: 150pt, show-points: false, fill-area: true, title: "fill, no points")
#line-chart(simple-data, width: 250pt, height: 150pt, show-points: true, show-values: true, title: "points + values")
#line-chart(simple-data, width: 250pt, height: 150pt, fill-area: true, fill-opacity: 80%, title: "fill, custom opacity")
#line-chart(simple-data, width: 250pt, height: 150pt, fill-area: true, line-interpolation: "catmull-rom", title: "fill follows the curve")
#line-chart(
  (labels: ("A", "B", "C", "D"), values: (20, -15, 30, -5)),
  width: 250pt, height: 150pt, fill-area: true, title: "fill across zero",
)

== Histogram options
#histogram(
  (2.1, 3.5, 5.1, 5.7, 6.2, 7.1, 8.0, 9.0),
  width: 250pt, height: 150pt, density: true, show-values: true, title: "density + values",
)

== Box plot options
#box-plot(
  (labels: ("A", "B"), boxes: (
    (min: 10, q1: 25, median: 35, q3: 50, max: 70),
    (min: 15, q1: 30, median: 42, q3: 55, max: 65),
  )),
  width: 250pt, height: 150pt, show-values: true, show-grid: true, title: "values + grid",
)

== Violin plot options
#violin-plot(
  (labels: ("A",), datasets: ((2, 3, 4, 5, 6, 7, 8),)),
  width: 200pt, height: 150pt, show-box: false, show-grid: false, title: "no box, no grid",
)

== Legend position: none
#multi-line-chart(multi-data, width: 250pt, height: 150pt, title: "legend-position: none", theme: (legend-position: "none"))

== Waterfall with types
#waterfall-chart(
  (labels: ("Start", "+A", "-B", "Sub", "+C", "Total"),
   values: (100, 50, -30, 120, 40, 160),
   types: ("total", "pos", "neg", "subtotal", "pos", "total")),
  width: 300pt, height: 150pt, title: "explicit types",
)

== Number format function
// A function `number-format` formats the numbers on axis ticks, value labels, row values
// and gradient legends, and may return content
#import "../src/util.typ": format-number
#let fr(v, digits: auto) = {
  let s = str(calc.round(v, digits: if digits == auto { 2 } else { digits }))
  s.replace(".", ",") + "\u{202F}€"
}
#assert.eq(format-number(1234.5, digits: 2, mode: fr), "1234,5\u{202F}€")
#assert.eq(format-number(1234.5, digits: 1, mode: (v, digits: auto) => [*#v*]), [*#1234.5*])
#assert.eq(format-number(1234.5, digits: 1, mode: "plain"), "1234.5")
#bar-chart(simple-data, width: 250pt, height: 150pt, show-values: true, title: "bar, function format", theme: (number-format: fr))
#horizontal-bar-chart(simple-data, width: 250pt, show-values: true, title: "rows, function format", theme: (number-format: fr))
#dumbbell-chart(
  (labels: ("A", "B"), start-values: (12.5, 20), end-values: (18, 15.25)),
  width: 250pt, title: "dumbbell, function format", theme: (number-format: fr),
)
#box-plot(
  (labels: ("A",), boxes: ((min: 10, q1: 25, median: 35, q3: 50, max: 70),)),
  width: 200pt, height: 150pt, show-values: true, title: "box plot, function format", theme: (number-format: (v, digits: auto) => [#v u]),
)
#heatmap(
  (rows: ("a", "b"), cols: ("x", "y"), values: ((1.5, 2), (3, 40000))),
  cell-size: 25pt, title: "gradient legend, function format", theme: (number-format: fr),
)

== Percent format function
// A function `percent-format` formats the percentages that pie, funnel, waffle, progress
// and ring charts print
#import "../src/util.typ": format-percent
#let fr-pct(v, digits: 1) = str(calc.round(v, digits: digits)).replace(".", ",") + "\u{202F}%"
#assert.eq(format-percent(12.5, (percent-format: auto)), "12.5%")
#assert.eq(format-percent(12.34, (percent-format: auto), digits: 0), "12%")
#assert.eq(format-percent(12.5, (percent-format: fr-pct)), "12,5\u{202F}%")
#assert.eq(format-percent(12.34, (percent-format: fr-pct), digits: 0), "12\u{202F}%")
#let fr-theme = (percent-format: fr-pct)
#pie-chart(simple-data, title: "pie, percent format", theme: fr-theme)
#funnel-chart(simple-data, width: 250pt, title: "funnel, percent format", theme: fr-theme)
#waffle-chart(simple-data, title: "waffle, percent format", theme: fr-theme)
#progress-bar(72, title: "progress bar, percent format", theme: fr-theme)
#circular-progress(45, title: "circular progress, percent format", theme: fr-theme)
#ring-progress(
  ((name: "Move", value: 75, max: 100), (name: "Stand", value: 10, max: 12)),
  title: "rings, percent format", theme: fr-theme,
)

== Number format function, numbers a chart prints itself
// Heatmap and correlation cells, gauge and radar scales, radial-bar values, the bubble
// size legend, sankey node values, parliament legends, ring values and metric cards
#import "../src/util.typ": format-label
#import "data.typ": heatmap-data, correlation-data, radar-data, bubble-data
#let fr-all = (number-format: fr, percent-format: fr-pct)
#assert.eq(format-label(1234.5, (number-format: fr), "plain"), "1234,5\u{202F}€")
#assert.eq(format-label(1234.5, (number-format: "auto"), "plain"), "plain")
#heatmap(heatmap-data, title: "heatmap cells, function format", theme: fr-all)
#correlation-matrix(correlation-data, title: "correlation matrix, function format", theme: fr-all)
#gauge-chart(65, title: "gauge, function format", theme: fr-all)
#radar-chart(radar-data, title: "radar scale, function format", theme: fr-all)
#radial-bar-chart((labels: ("A", "B", "C"), values: (85, 62, 30)), title: "radial bar, function format", theme: fr-all)
#bubble-chart(bubble-data, size-label: "Size", title: "bubble size legend, function format", theme: fr-all)
#sankey-chart(
  (nodes: ("A", "B", "C"), flows: ((from: 0, to: 1, value: 5000), (from: 0, to: 2, value: 2000))),
  show-values: true, title: "sankey, function format", theme: fr-all,
)
#parliament-chart((labels: ("A", "B", "C"), values: (120, 95, 70)), title: "parliament, function format", theme: fr-all)
#ring-progress(
  ((name: "Move", value: 75, max: 100), (name: "Stand", value: 10, max: 12)),
  title: "rings value / max, function format", theme: fr-all,
)
#metric-card(value: 1234.5, label: "Revenue", delta: 12.5, theme: fr-all)
