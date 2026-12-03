// errors.typ - Error-path cases: bad input has to stop the compile with a clear message
//
// Typst cannot catch an assertion or a panic, so each case is its own compile:
//   typst compile --root . --input case=<key> tests/errors.typ
// `just test-errors` runs every case and checks that the compile fails and that
// the error text contains the case's message fragment. test-all does not include
// this file, because every case ends the compile with an error.
//
// A case is `key: (closure, fragment)`. The closure calls a chart or a data helper
// with input that breaks one rule. The fragment is the part of the message that
// names the chart and the rule. It contains no double quote and no backslash,
// because the recipe reads it back from `typst query`, which prints JSON.
//
// `--input case=list` prints nothing visible. It adds one `<case>` metadata value
// per case ("key|fragment"), which the recipe reads with `typst query`.

#import "../src/lib.typ": *

#let cases = (
  // validate-simple-data
  simple-length: (
    () => bar-chart((labels: ("a", "b"), values: (1,))),
    "bar-chart: labels (2) and values (1) must have same length",
  ),
  simple-type: (
    () => bar-chart(3),
    "bar-chart: data must be a dictionary or array",
  ),
  // validate-series-data
  series-length: (
    () => grouped-bar-chart((labels: ("a", "b"), series: ((name: "s", values: (1,)),))),
    "grouped-bar-chart: series 's' has 1 values but 2 labels",
  ),
  // validate-scatter-data
  scatter-length: (
    () => scatter-plot((x: (1, 2), y: (1,))),
    "scatter-plot: x (2) and y (1) must have same length",
  ),
  // validate-bubble-data
  bubble-size: (
    () => bubble-chart((x: (1,), y: (1,))),
    "bubble-chart: data must have 'size' key",
  ),
  // validate-heatmap-data
  heatmap-rows: (
    () => heatmap((rows: ("a", "b"), cols: ("c",), values: ((1,),))),
    "heatmap: values has 1 rows but 2 row labels",
  ),
  // validate-calendar-data
  calendar-length: (
    () => calendar-heatmap((dates: ("2024-01-01",), values: ())),
    "calendar-heatmap: dates (1) and values (0) must have same length",
  ),
  // heatmap.typ, date parsing
  calendar-date-format: (
    () => calendar-heatmap((dates: ("2024/01/01",), values: (1,))),
    "calendar-heatmap: dates must be YYYY-MM-DD",
  ),
  // validate-correlation-data
  correlation-square: (
    () => correlation-matrix((labels: ("a", "b"), values: ((1,),))),
    "correlation-matrix: values must be a square matrix matching labels length",
  ),
  // validate-number
  number-type: (
    () => gauge-chart("x"),
    "gauge-chart: value must be a number, got string",
  ),
  // validate-boxplot-data
  boxplot-key: (
    () => box-plot((labels: ("a",), boxes: ((min: 1, q1: 2, median: 3, q3: 4),))),
    "box-plot: box[0] must have 'max' key",
  ),
  // validate-dual-axis-data
  dual-axis-right: (
    () => dual-axis-chart((labels: ("a",), left: (name: "l", values: (1,)))),
    "dual-axis-chart: data must have 'right' key",
  ),
  // validate-ring-data
  ring-max: (
    () => ring-progress(((name: "a", value: 1, max: 0),)),
    "ring-progress: entries[0].max must be positive",
  ),
  // validate-histogram-data
  histogram-type: (
    () => histogram((1, "x")),
    "histogram: values[1] must be numeric, got string",
  ),
  // validate-grouped-stacked-data
  grouped-stacked-length: (
    () => grouped-stacked-bar-chart((
      labels: ("a", "b"),
      groups: ((name: "g", segments: ((name: "s", values: (1,)),)),),
    )),
    "grouped-stacked-bar-chart: segment 's' has 1 values but 2 labels",
  ),
  // validate-chord-data
  chord-rows: (
    () => chord-diagram((labels: ("a", "b"), matrix: ((1, 2),))),
    "chord-diagram: matrix must have 2 rows to match labels, got 1",
  ),
  // validate-sankey-data
  sankey-range: (
    () => sankey-chart((nodes: ("a", "b"), flows: ((from: 0, to: 9, value: 1),))),
    "sankey-chart: flows[0].to index out of range",
  ),
  // validate-bullet-data
  bullet-ranges: (
    () => bullet-chart(5, 8, (1, 2)),
    "bullet-chart: ranges must have exactly 3 thresholds",
  ),
  // validate-bullet-charts-data
  bullets-empty: (
    () => bullet-charts((bullets: ())),
    "bullet-charts: bullets must not be empty",
  ),
  // validate-slope-data
  slope-length: (
    () => slope-chart((labels: ("a",), start-values: (1,), end-values: ())),
    "slope-chart: labels (1) and end-values (0) must have same length",
  ),
  // validate-dumbbell-data
  dumbbell-length: (
    () => dumbbell-chart((labels: ("a",), start-values: (1,), end-values: ())),
    "dumbbell-chart: labels (1) and end-values (0) must have same length",
  ),
  // validate-diverging-data
  diverging-length: (
    () => diverging-bar-chart((labels: ("a",), left-values: (1,), right-values: (1, 2))),
    "diverging-bar-chart: right-values (2) must match labels length (1)",
  ),
  // validate-multi-scatter-data
  multi-scatter-points: (
    () => multi-scatter-plot((series: ((name: "s", points: ()),))),
    "multi-scatter-plot: series 's' must have at least one point",
  ),
  // validate-multi-bubble-data
  multi-bubble-point: (
    () => multi-bubble-chart((series: ((name: "s", points: ((1, 2),)),))),
    "multi-bubble-chart: series 's' point[0] must have at least 3 elements",
  ),
  // validate-violin-data
  violin-dataset: (
    () => violin-plot((labels: ("a",), datasets: ((),))),
    "violin-plot: datasets[0] must not be empty",
  ),
  // validate-sunburst-data
  sunburst-value: (
    () => sunburst-chart((name: "r", children: ((name: "a"),))),
    "sunburst-chart: children[0] must have 'value' key",
  ),
  // validate-timeline-data
  timeline-title: (
    () => timeline-chart((events: ((date: "2024"),))),
    "timeline-chart: events[0] must have 'title' key",
  ),
  // validate-wordcloud-data
  wordcloud-weight: (
    () => word-cloud((words: ((text: "a"),))),
    "word-cloud: words[0] must have 'weight' key",
  ),
  // validate-gantt-data
  gantt-order: (
    () => gantt-chart((tasks: ((name: "x", start: 5, end: 2),))),
    "gantt-chart: tasks[0] start (5) must be less than end (2)",
  ),
  // validate-line-style
  line-interpolation: (
    () => line-chart((labels: ("a", "b"), values: (1, 2)), line-interpolation: "x"),
    "line-chart: line-interpolation must be",
  ),
  line-radius: (
    () => line-chart((labels: ("a", "b"), values: (1, 2)), smooth-radius: 9),
    "line-chart: smooth-radius must be an integer from 0 to 5",
  ),
  // pie.typ, percent-texts
  pie-percent-texts: (
    () => pie-chart((labels: ("a", "b"), values: (1, 2)), percent-texts: ("1",)),
    "pie-chart: percent-texts (1) and values (2) must have same length",
  ),
  // parliament.typ, fill-order
  parliament-fill-order: (
    () => parliament-chart((labels: ("a",), values: (1,)), fill-order: "x"),
    "parliament-chart: fill-order must be",
  ),
  // util.typ, normalize-errors
  errors-length: (
    () => bar-chart((labels: ("a", "b"), values: (1, 2)), errors: (1,)),
    "errors length (1) must match data length (2)",
  ),
  // data.typ, load-simple
  load-simple-type: (
    () => load-simple(3),
    "load-simple: expected dict or array, got integer",
  ),
  // data.typ, load-series
  load-series-type: (
    () => load-series(3),
    "load-series: expected dict or array, got integer",
  ),
  // data.typ, load-scatter
  load-scatter-dict: (
    () => load-scatter((a: 1)),
    "load-scatter: dict must have 'x' and 'y' keys",
  ),
  load-scatter-elements: (
    () => load-scatter((1, 2)),
    "load-scatter: array elements must be dicts or arrays",
  ),
  load-scatter-type: (
    () => load-scatter(3),
    "load-scatter: expected dict or array",
  ),
  // data.typ, load-bubble
  load-bubble-dict: (
    () => load-bubble((x: (1,), y: (1,))),
    "load-bubble: dict must have 'x', 'y', and 'size' keys",
  ),
  load-bubble-elements: (
    () => load-bubble((1, 2)),
    "load-bubble: array elements must be dicts or arrays",
  ),
  load-bubble-type: (
    () => load-bubble(3),
    "load-bubble: expected dict or array",
  ),
  // data.typ, load-hierarchy
  load-hierarchy-dict: (
    () => load-hierarchy((value: 1)),
    "load-hierarchy: dict must have 'name' key",
  ),
  load-hierarchy-type: (
    () => load-hierarchy(3),
    "load-hierarchy: expected dict or array",
  ),
)

#let key = sys.inputs.at("case", default: none)

#if key == "list" {
  for (k, (_, fragment)) in cases {
    assert(not fragment.contains("\"") and not fragment.contains("\\"),
      message: "errors.typ: the fragment of " + k + " contains a quote or a backslash")
    [#metadata(k + "|" + fragment) <case>]
  }
} else if key in cases {
  (cases.at(key).first())()
} else {
  panic("errors.typ: pass --input case=<key> or --input case=list; unknown case: " + repr(key))
}
