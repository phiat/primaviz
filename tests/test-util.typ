// test-util.typ — Assertions on the pure helpers in util.typ: contrast, colour ramps,
// error normalisation, nice ticks, the tick labels of the horizontal charts and the calendar

#import "../src/util.typ": own-digits, format-number, format-label, contrast-ratio, contrast-text, lerp-color, heat-color, normalize-errors, nice-ticks, day-of-week
#import "../src/primitives/rows.typ": linear-x-ticks
#import "../src/primitives/axes.typ": tick-labels
#import "../src/theme.typ": default-theme

#set page(margin: 0.5cm)

= Utility helpers

// Two numbers within `eps` of each other
#let close(a, b, eps: 1e-6) = calc.abs(a - b) < eps
// Two colours whose rgb components differ by under half a percent
#let same-color(a, b) = rgb(a).components().zip(rgb(b).components()).all(((x, y)) => calc.abs(x / 1% - y / 1%) < 0.5)

== format-number
// `str` writes a negative number with a true minus sign (U+2212) on current compilers and a
// hyphen on older ones, so the comparison treats the two as the same
#let ascii(s) = s.replace("−", "-")
#assert.eq(format-number(1234.5, digits: 1, mode: "comma"), "1,234.5")
#assert.eq(ascii(format-number(-123, digits: 0, mode: "comma")), "-123")
#assert.eq(ascii(format-number(-1234.5, digits: 1, mode: "comma")), "-1,234.5")
#assert.eq(ascii(format-number(-999999, digits: 0, mode: "comma")), "-999,999")
#assert.eq(ascii(format-number(-123, digits: 0, mode: "plain")), "-123")
#assert.eq(ascii(format-number(-12.5, digits: 1, mode: "percent")), "-12.5%")
#assert.eq(format-number(15000, digits: 1, mode: "si"), "15k")

// format-label: "auto" returns the chart's own text, the other string modes call
// format-number with the digits the chart gives, a function gets `digits: auto`
#let label-of(mode, v, digits: 1) = ascii(format-label(v, (number-format: mode), "own", digits: digits))
#assert.eq(label-of("auto", 1234.5), "own")
#assert.eq(label-of("auto", -15000), "own")
#assert.eq(label-of("si", 1234.5), "1.2k")
#assert.eq(label-of("si", 15000), "15k")
#assert.eq(label-of("si", -1234.5), "-1.2k")
#assert.eq(label-of("si", -15000), "-15k")
#assert.eq(label-of("comma", 1234.5), "1,234.5")
#assert.eq(label-of("comma", 1234.5, digits: 0), "1,235")
#assert.eq(label-of("comma", 15000), "15,000")
#assert.eq(label-of("comma", -1234.5), "-1,234.5")
#assert.eq(label-of("comma", -15000), "-15,000")
#assert.eq(label-of("plain", 1234.5), "1234.5")
#assert.eq(label-of("plain", 1234.5, digits: 0), "1235")
#assert.eq(label-of("plain", 15000), "15000")
#assert.eq(label-of("plain", -1234.5), "-1234.5")
#assert.eq(label-of("percent", 1234.5), "1234.5%")
#assert.eq(label-of("percent", 15000), "15000%")
#assert.eq(label-of("percent", -1234.5), "-1234.5%")
#assert.eq(label-of("percent", 7, digits: 0), "7%")
#assert.eq(format-label(1234.5, (number-format: "comma"), "own"), format-number(1234.5, digits: 1, mode: "comma"))
#assert.eq(format-label(1234.5, (number-format: (v, digits: auto) => [#digits #v]), "own"), [#auto #1234.5])

== own-digits
#assert.eq(own-digits(12), 0)
#assert.eq(own-digits(5.0), 0)
#assert.eq(own-digits(7.25), 2)
#assert.eq(own-digits(-3.5), 1)
#assert.eq(own-digits(0.12345), 3)

== contrast-ratio and contrast-text
// WCAG: black on white is 21:1, a colour on itself is 1:1, the ratio is symmetric
#assert(close(contrast-ratio(black, white), 21, eps: 0.01))
#assert(close(contrast-ratio(white, white), 1))
#assert(close(contrast-ratio(rgb("#e15759"), white), contrast-ratio(white, rgb("#e15759"))))
// The doc comment's example: white on #e15759 is 3.6:1 and black 5.8:1
#assert(close(contrast-ratio(white, rgb("#e15759")), 3.6, eps: 0.1))
#assert(close(contrast-ratio(black, rgb("#e15759")), 5.8, eps: 0.1))
#assert.eq(contrast-text(black), white)
#assert.eq(contrast-text(white), black)
#assert.eq(contrast-text(rgb("#e15759")), black)
// A theme's own text colours are preferred when they reach the ratio
#let soft = (text-color: rgb("#e5e7eb"), text-color-inverse: rgb("#111827"))
#assert.eq(contrast-text(rgb("#1f2937"), theme: soft), rgb("#e5e7eb"))
#assert.eq(contrast-text(rgb("#f9fafb"), theme: soft), rgb("#111827"))

== lerp-color and heat-color
// The factor is clamped to 0..1, and a reversed ramp at 0 is the plain ramp at 1
#assert.eq(lerp-color(red, blue, -1), lerp-color(red, blue, 0))
#assert.eq(lerp-color(red, blue, 2), lerp-color(red, blue, 1))
#assert(same-color(lerp-color(red, blue, 0), red))
#assert(same-color(lerp-color(red, blue, 1), blue))
#assert.eq(heat-color(0, palette: "heat", reverse: true), heat-color(1, palette: "heat"))
// The ends of the viridis ramp are its first and last stops
#assert(same-color(heat-color(0), rgb("#440154")))
#assert(same-color(heat-color(1), rgb("#fde725")))

== normalize-errors
#assert.eq(normalize-errors(none, 3), none)
#assert.eq(normalize-errors((1, 2), 2), ((low: 1, high: 1), (low: 2, high: 2)))
#assert.eq(normalize-errors(((1, 2), (3, 4)), 2), ((low: 1, high: 2), (low: 3, high: 4)))

== nice-ticks
#assert.eq(nice-ticks(0, 97).ticks, (0, 20, 40, 60, 80, 100))
#assert.eq(nice-ticks(0, 97).step, 20)
#assert.eq(nice-ticks(0, 97).digits, 0)
#assert.eq(nice-ticks(0, 1).step, 0.2)
#assert.eq(nice-ticks(0, 1).digits, 1)
// Whatever the range: the ticks cover the data, are evenly spaced by `step`, and the
// first and last tick are `min` and `max`
#for (lo, hi) in ((0, 97), (0, 1), (-5, 5), (3, 3.2), (1200, 98000), (-0.04, 0.03), (0, 1000000)) {
  let nt = nice-ticks(lo, hi)
  assert(nt.min <= lo and nt.max >= hi, message: "ticks cover " + repr((lo, hi)))
  assert(nt.ticks.first() == nt.min and nt.ticks.last() == nt.max, message: "ends of " + repr((lo, hi)))
  for (a, b) in nt.ticks.zip(nt.ticks.slice(1)) {
    assert(close(b - a, nt.step, eps: nt.step * 1e-6), message: "even steps for " + repr((lo, hi)))
  }
}
#assert(0 in nice-ticks(-5, 5).ticks)
// An explicit step is honoured
#assert.eq(nice-ticks(0, 97, step: 25).step, 25)

// linear-x-ticks: the tick labels of the horizontal charts (horizontal bar, lollipop,
// dumbbell, diverging, bullet). They come from `tick-labels`, the function the cartesian
// charts use. With `number-format: "auto"`, every label of an axis is in SI once any
// tick shown is 10000 or more.
#let x-labels(nt, lo, hi, theme: default-theme) = linear-x-ticks(nt, lo, hi, 0pt, 100pt, theme).map(tk => ascii(tk.label))
// Axes with a tick of 10000 or more: all labels in SI, the ticks below 10000 included
#let nt20k = nice-ticks(0, 20000)
#assert.eq(x-labels(nt20k, nt20k.min, nt20k.max), ("0", "5k", "10k", "15k", "20k"))
#let nt12k = nice-ticks(0, 12000)
#assert.eq(x-labels(nt12k, nt12k.min, nt12k.max), ("0", "2k", "4k", "6k", "8k", "10k", "12k"))
#let nt-neg = nice-ticks(-15000, 5000)
#assert.eq(x-labels(nt-neg, nt-neg.min, nt-neg.max), ("-15k", "-10k", "-5k", "0", "5k"))
#let nt-m = nice-ticks(0, 2500000)
#assert.eq(x-labels(nt-m, nt-m.min, nt-m.max), ("0", "500k", "1M", "1.5M", "2M", "2.5M"))
// A tick of exactly 10000 is enough
#let nt-edge = (min: 0, max: 10000, step: 5000, ticks: (0, 5000, 10000), digits: 0)
#assert.eq(x-labels(nt-edge, 0, 10000), ("0", "5k", "10k"))
// Axes with every tick below 10000 keep their plain labels
#let nt8k = nice-ticks(0, 8000)
#assert.eq(x-labels(nt8k, nt8k.min, nt8k.max), ("0", "2000", "4000", "6000", "8000"))
#let nt-small = nice-ticks(0, 1)
#assert.eq(x-labels(nt-small, nt-small.min, nt-small.max), ("0", "0.2", "0.4", "0.6", "0.8", "1"))
#let nt-1k = nice-ticks(1000, 1100)
#assert.eq(x-labels(nt-1k, nt-1k.min, nt-1k.max), ("1000", "1020", "1040", "1060", "1080", "1100"))
// A tick outside the drawn range is not part of the axis: 0 to 9500 draws 0 to 8000
#let nt95 = nice-ticks(0, 9500)
#assert.eq(nt95.ticks.last(), 10000)
#assert.eq(x-labels(nt95, 0, 9500), ("0", "2000", "4000", "6000", "8000"))
// The other modes keep their own notation on a big axis
#let theme-plain = (..default-theme, number-format: "plain")
#assert.eq(x-labels(nt20k, 0, 20000, theme: theme-plain), ("0", "5000", "10000", "15000", "20000"))
#let theme-comma = (..default-theme, number-format: "comma")
#assert.eq(x-labels(nt20k, 0, 20000, theme: theme-comma), ("0", "5,000", "10,000", "15,000", "20,000"))
#let theme-si = (..default-theme, number-format: "si")
#assert.eq(x-labels(nt8k, 0, 8000, theme: theme-si), ("0", "2k", "4k", "6k", "8k"))
// The labels equal the cartesian charts' labels for the same ticks
#for nt in (nt20k, nt12k, nt-neg, nt-m, nt-edge, nt8k, nt-small, nt-1k) {
  assert.eq(
    linear-x-ticks(nt, nt.min, nt.max, 0pt, 100pt, default-theme).map(tk => tk.label),
    tick-labels(nt, default-theme),
    message: "same labels as the cartesian axis for " + repr(nt.ticks),
  )
}
// Positions and values do not depend on the labels
#assert.eq(
  linear-x-ticks(nt20k, 0, 20000, 10pt, 110pt, default-theme).map(tk => (tk.x, tk.value)),
  ((10pt, 0), (35pt, 5000), (60pt, 10000), (85pt, 15000), (110pt, 20000)),
)

== day-of-week
// 0 = Monday ... 6 = Sunday
#assert.eq(day-of-week("2024-01-01"), 0)
#assert.eq(day-of-week("2024-02-29"), 3)
#assert.eq(day-of-week("2023-12-31"), 6)
#assert.eq(day-of-week("2000-02-29"), 1)
All helper assertions passed.
