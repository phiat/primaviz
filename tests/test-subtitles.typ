// test-subtitles.typ — Every titled chart draws a subtitle below its title
//
// Each case is built twice, with and without a subtitle. The test fails when the
// subtitle does not make the chart taller; the rendered pages show where it sits.

#import "../src/lib.typ": *
#import "data.typ": simple-data, multi-data, scatter-data, bubble-data, multi-scatter-data, multi-bubble-data, heatmap-data, calendar-data, correlation-data, radar-data, histogram-data

#set page(margin: 0.5cm)

#let (W, H, S) = (230pt, 90pt, 120pt)

#let grouped-stacked-data = (
  labels: ("Q1", "Q2", "Q3"),
  groups: (
    (name: "A", segments: (
      (name: "Online", values: (40, 50, 60)),
      (name: "Retail", values: (30, 35, 40)),
    )),
    (name: "B", segments: (
      (name: "Online", values: (25, 30, 35)),
      (name: "Retail", values: (20, 25, 30)),
    )),
  ),
)
#let dual-data = (
  labels: ("Q1", "Q2", "Q3", "Q4"),
  left: (name: "Revenue", values: (100, 150, 130, 180)),
  right: (name: "Growth %", values: (10, 15, 12, 18)),
)
#let waterfall-data = (labels: ("Start", "Sales", "Costs", "End"), values: (100, 40, -30, 110))
#let box-data = (
  labels: ("A", "B", "C"),
  boxes: (
    (min: 10, q1: 25, median: 35, q3: 50, max: 70),
    (min: 15, q1: 30, median: 42, q3: 55, max: 65),
    (min: 5, q1: 20, median: 28, q3: 40, max: 60),
  ),
)
#let violin-data = (
  labels: ("A", "B"),
  datasets: (
    (2, 3, 3, 4, 4, 5, 5, 5, 6, 6, 7, 8, 9, 12, 15),
    (1, 2, 2, 3, 3, 3, 4, 4, 5, 5, 6, 7, 8, 10, 11),
  ),
)
#let bump-data = (
  labels: ("2022", "2023", "2024"),
  series: (
    (name: "Team A", values: (1, 2, 1)),
    (name: "Team B", values: (2, 1, 2)),
  ),
)
#let funnel-data = (labels: ("Visitors", "Leads", "Closed"), values: (1000, 400, 90))
#let share-data = (labels: ("A", "B", "C"), values: (45, 30, 25))
#let slope-data = (
  labels: ("A", "B", "C"),
  start-values: (85, 70, 60),
  end-values: (65, 90, 55),
  start-label: "2023",
  end-label: "2024",
)
#let diverging-data = (
  labels: ("A", "B", "C"),
  left-values: (45, 30, 60),
  right-values: (55, 70, 40),
  left-label: "Disagree",
  right-label: "Agree",
)
#let sankey-data = (
  nodes: ("Budget", "Rent", "Food"),
  flows: ((from: 0, to: 1, value: 60), (from: 0, to: 2, value: 40)),
)
#let chord-data = (labels: ("A", "B", "C"), matrix: ((0, 10, 5), (8, 0, 7), (4, 6, 0)))
#let gantt-data = (tasks: (
  (name: "Design", start: 0, end: 3),
  (name: "Build", start: 2, end: 6),
))
#let timeline-data = (events: (
  (date: "2023", title: "Founded"),
  (date: "2024", title: "Series A"),
))
#let sunburst-data = (name: "Root", value: 100, children: (
  (name: "X", value: 60, children: ((name: "X1", value: 35), (name: "X2", value: 25))),
  (name: "Y", value: 40),
))
#let cloud-data = (words: (
  (text: "Typst", weight: 100), (text: "Charts", weight: 70), (text: "Data", weight: 40),
))
#let ring-data = ((name: "Move", value: 75, max: 100), (name: "Stand", value: 10, max: 12))
#let bullet-data = (bullets: (
  (value: 275, target: 250, ranges: (150, 225, 300), title: "Revenue"),
  (value: 82, target: 90, ranges: (60, 80, 100), title: "Score"),
))

// name, and a function from the named arguments (title, subtitle) to the chart
#let cases = (
  ("bar-chart", a => bar-chart(simple-data, width: W, height: H, ..a)),
  ("horizontal-bar-chart", a => horizontal-bar-chart(simple-data, width: W, height: H, ..a)),
  ("grouped-bar-chart", a => grouped-bar-chart(multi-data, width: W, height: H, ..a)),
  ("stacked-bar-chart", a => stacked-bar-chart(multi-data, width: W, height: H, ..a)),
  ("grouped-stacked-bar-chart", a => grouped-stacked-bar-chart(grouped-stacked-data, width: W, height: H, ..a)),
  ("line-chart", a => line-chart(simple-data, width: W, height: H, ..a)),
  ("multi-line-chart", a => multi-line-chart(multi-data, width: W, height: H, ..a)),
  ("dual-axis-chart", a => dual-axis-chart(dual-data, width: W, height: H, ..a)),
  ("area-chart", a => area-chart(simple-data, width: W, height: H, ..a)),
  ("stacked-area-chart", a => stacked-area-chart(multi-data, width: W, height: H, ..a)),
  ("pie-chart", a => pie-chart(share-data, size: S, ..a)),
  ("radar-chart", a => radar-chart(radar-data, size: S, ..a)),
  ("scatter-plot", a => scatter-plot(scatter-data, width: W, height: H, ..a)),
  ("multi-scatter-plot", a => multi-scatter-plot(multi-scatter-data, width: W, height: H, ..a)),
  ("bubble-chart", a => bubble-chart(bubble-data, width: W, height: H, ..a)),
  ("multi-bubble-chart", a => multi-bubble-chart(multi-bubble-data, width: W, height: H, ..a)),
  ("gauge-chart", a => gauge-chart(65, size: S, ..a)),
  ("progress-bars", a => progress-bars(simple-data, width: W, ..a)),
  ("ring-progress", a => ring-progress(ring-data, size: S, ..a)),
  ("heatmap", a => heatmap(heatmap-data, ..a)),
  ("calendar-heatmap", a => calendar-heatmap(calendar-data, ..a)),
  ("correlation-matrix", a => correlation-matrix(correlation-data, ..a)),
  ("funnel-chart", a => funnel-chart(funnel-data, width: W, height: H, ..a)),
  ("waterfall-chart", a => waterfall-chart(waterfall-data, width: W, height: H, ..a)),
  ("box-plot", a => box-plot(box-data, width: W, height: H, ..a)),
  ("violin-plot", a => violin-plot(violin-data, width: W, height: H, ..a)),
  ("histogram", a => histogram(histogram-data, width: W, height: H, ..a)),
  ("treemap", a => treemap(share-data, width: W, height: H, ..a)),
  ("lollipop-chart", a => lollipop-chart(simple-data, width: W, height: H, ..a)),
  ("horizontal-lollipop-chart", a => horizontal-lollipop-chart(simple-data, width: W, height: H, ..a)),
  ("sankey-chart", a => sankey-chart(sankey-data, width: W, height: H, ..a)),
  ("chord-diagram", a => chord-diagram(chord-data, size: S, ..a)),
  ("bullet-charts", a => bullet-charts(bullet-data, width: W, ..a)),
  ("slope-chart", a => slope-chart(slope-data, width: W, height: H, ..a)),
  ("dumbbell-chart", a => dumbbell-chart(slope-data, width: W, height: H, ..a)),
  ("diverging-bar-chart", a => diverging-bar-chart(diverging-data, width: W, height: H, ..a)),
  ("gantt-chart", a => gantt-chart(gantt-data, width: W, height: H, ..a)),
  ("timeline-chart", a => timeline-chart(timeline-data, width: W, ..a)),
  ("waffle-chart", a => waffle-chart(share-data, size: S, ..a)),
  ("bump-chart", a => bump-chart(bump-data, width: W, height: H, ..a)),
  ("parliament-chart", a => parliament-chart(share-data, size: S, ..a)),
  ("radial-bar-chart", a => radial-bar-chart(share-data, size: S, ..a)),
  ("sunburst-chart", a => sunburst-chart(sunburst-data, size: S, inner-radius: 20pt, ring-width: 20pt, ..a)),
  ("word-cloud", a => word-cloud(cloud-data, width: W, height: H, ..a)),
)

// Every case is taller with a subtitle than without
#context for (name, make) in cases {
  let plain = measure(make((title: name))).height
  let with-subtitle = measure(make((title: name, subtitle: "Subtitle"))).height
  assert(with-subtitle > plain, message: name + ": a subtitle does not make the chart taller")
}

// One page of eight charts at a time, two columns
#for (i, chunk) in cases.chunks(8).enumerate() {
  if i > 0 { pagebreak() }
  grid(
    columns: (1fr, 1fr),
    row-gutter: 6pt,
    ..chunk.map(((name, make)) => align(center, make((title: name, subtitle: "A subtitle under the title")))),
  )
}
