// test-util.typ — Assertions on the pure helpers in util.typ: contrast, colour ramps,
// error normalisation, nice ticks and the calendar

#import "../src/util.typ": own-digits, format-number, format-label, contrast-ratio, contrast-text, lerp-color, heat-color, normalize-errors, nice-ticks, day-of-week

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

== day-of-week
// 0 = Monday ... 6 = Sunday
#assert.eq(day-of-week("2024-01-01"), 0)
#assert.eq(day-of-week("2024-02-29"), 3)
#assert.eq(day-of-week("2023-12-31"), 6)
#assert.eq(day-of-week("2000-02-29"), 1)
All helper assertions passed.
