// ─────────────────────────────────────────────────────────────────────────────
// gates.typ — Logic gate symbols (US/ANSI shapes) for CS course documents
//
// Usage:
//   #import "../gates.typ": gate
//   #gate("AND")                          // inputs A, B and output Y labeled
//   #gate("XOR", a: "X", b: "Z", y: "S")  // custom labels
//   #gate("NOR", a: "", b: "", y: "")     // no labels
//
// Circuits: draw gates and wires at absolute positions inside a canvas.
//   #circuit(200pt, 44pt, {
//     gate-at("AND", 24pt, 8pt)
//     wire((10pt, 15pt), (24pt, 15pt))
//     junction(30pt, 7pt)
//     node(0pt, 9.5pt, [A])
//   })
// Pin positions relative to gate-at(kind, x, y), with h = 28pt, w = 36pt:
//   inputs at (x, y + 7pt) and (x, y + 21pt); one-input gates at (x, y + 14pt)
//   output at (x + 60pt, y + 14pt) for AND/OR, + 6pt with a bubble,
//   + 6pt more for XOR/XNOR; NOT at (x + 55.2pt, y + 14pt)
//
// Kinds: "AND", "OR", "XOR", "NAND", "NOR", "XNOR", "NOT", "BUFFER"
// One-input gates (NOT, BUFFER) use the label `a` only.
//
// Requires Typst 0.13 or newer (uses `curve`).
// ─────────────────────────────────────────────────────────────────────────────

#let gate(
  kind,
  a: "A",
  b: "B",
  y: "Y",
  h: 28pt,             // height of the gate body
  w: 36pt,             // length of the gate body
  lead: 12pt,          // length of input and output wires
  label-size: 9pt,
  label-space: auto,
  color: rgb("#111111"),
) = {
  let st = 0.9pt + color
  let k = 0.5523                      // Bézier constant for a quarter circle
  let r = 3pt                         // radius of the inverting bubble
  // space for the labels (none if all labels are empty)
  let lx = if label-space != auto { label-space } else if a == "" and b == "" and y == "" { 0pt } else { 10pt }
  let c = 0.25 * w                    // depth of the curved back of OR shapes

  let bubble = kind in ("NOT", "NAND", "NOR", "XNOR")
  let one-input = kind in ("NOT", "BUFFER")
  let curved-back = kind in ("OR", "NOR", "XOR", "XNOR")
  let ox = if kind in ("XOR", "XNOR") { 6pt } else { 0pt }

  let tip = if one-input { 0.7 * w } else { ox + w }
  let out-end = tip + (if bubble { 2 * r } else { 0pt })
  let in-end = if curved-back { 0.375 * c } else { 0pt }
  let bx = lx + lead                  // x where the gate body starts

  // ── Body outline ────────────────────────────────────────────────────────
  let body = if kind in ("AND", "NAND") {
    let a0 = w - h / 2
    let r2 = h / 2
    curve(
      stroke: st,
      curve.move((0pt, 0pt)),
      curve.line((a0, 0pt)),
      curve.cubic((a0 + k * r2, 0pt), (w, h / 2 - k * r2), (w, h / 2)),
      curve.cubic((w, h / 2 + k * r2), (a0 + k * r2, h), (a0, h)),
      curve.line((0pt, h)),
      curve.line((0pt, 0pt)),
    )
  } else if one-input {
    polygon(
      stroke: st,
      (0pt, 0.1 * h), (0.7 * w, h / 2), (0pt, 0.9 * h),
    )
  } else {
    curve(
      stroke: st,
      curve.move((ox, 0pt)),
      curve.cubic((ox + 0.5 * w, 0pt), (ox + 0.85 * w, 0.2 * h), (ox + w, h / 2)),
      curve.cubic((ox + 0.85 * w, 0.8 * h), (ox + 0.5 * w, h), (ox, h)),
      curve.quad((ox + c, h / 2), (ox, 0pt)),
    )
  }

  let inputs = if one-input { ((h / 2, a),) } else { ((h / 4, a), (3 * h / 4, b)) }
  let total = bx + out-end + lead + lx

  box(width: total, height: h, baseline: 50% - 3pt, {
    place(dx: bx, dy: 0pt, body)

    // Second back curve of XOR and XNOR
    if kind in ("XOR", "XNOR") {
      place(dx: bx, dy: 0pt, curve(
        stroke: st,
        curve.move((0pt, h)),
        curve.quad((c, h / 2), (0pt, 0pt)),
      ))
    }

    // Input wires and labels
    for (iy, label) in inputs {
      place(line(start: (lx, iy), end: (bx + in-end, iy), stroke: st))
      if label != "" {
        place(dx: 0pt, dy: iy - 0.55 * label-size,
          text(size: label-size, style: "italic", label))
      }
    }

    // Inverting bubble
    if bubble {
      place(dx: bx + tip, dy: h / 2 - r,
        circle(radius: r, stroke: st, fill: white))
    }

    // Output wire and label
    place(line(start: (bx + out-end, h / 2), end: (bx + out-end + lead, h / 2), stroke: st))
    if y != "" {
      place(dx: bx + out-end + lead + 2pt, dy: h / 2 - 0.55 * label-size,
        text(size: label-size, style: "italic", y))
    }
  })
}

// ── Circuit helpers ───────────────────────────────────────────────────────────

#let circuit-color = rgb("#111111")

// Canvas for a circuit; everything inside is placed absolutely
#let circuit(width, height, body) = box(width: width, height: height, body)

// Gate without labels at position (x, y) = top-left corner of its box
#let gate-at(kind, x, y) = place(dx: x, dy: y, gate(kind, a: "", b: "", y: ""))

// Wire through a list of points: wire((x1, y1), (x2, y2), ...)
#let wire(..pts) = {
  let p = pts.pos()
  place(curve(
    stroke: 0.9pt + circuit-color,
    curve.move(p.first()),
    ..p.slice(1).map(q => curve.line(q)),
  ))
}

// Dot where a wire branches
#let junction(x, y) = place(dx: x - 1.8pt, dy: y - 1.8pt,
  circle(radius: 1.8pt, fill: circuit-color))

// Signal name (top-left corner at x, y)
#let node(x, y, body) = place(dx: x, dy: y, text(size: 9pt, style: "italic", body))

// IEC block symbol (e.g. a half-adder): rectangle with a title and pin names.
// Pins are spread evenly: input i sits at (x, y + height * (i + 1) / (n + 1)),
// output i at (x + width, ...) in the same way.
#let iec-box(x, y, width: 56pt, height: 48pt, title: [HA], inputs: ([A], [B]), outputs: ([S], [C])) = {
  place(dx: x, dy: y, rect(width: width, height: height, stroke: 0.9pt + circuit-color))
  place(dx: x, dy: y + 4pt,
    box(width: width, align(center, text(size: 9pt, weight: "bold", title))))
  for (i, n) in inputs.enumerate() {
    let py = y + height * (i + 1) / (inputs.len() + 1)
    place(dx: x + 4pt, dy: py - 4.5pt, text(size: 8pt, n))
  }
  for (i, n) in outputs.enumerate() {
    let py = y + height * (i + 1) / (outputs.len() + 1)
    place(dx: x, dy: py - 4.5pt, box(width: width - 4pt, align(right, text(size: 8pt, n))))
  }
}
