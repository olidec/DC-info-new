// ─────────────────────────────────────────────────────────────────────────────
// Solutions — Lesson 12: Logic Gates
//
// The answer key on the last pages is included by default so students can
// check their own work. To compile a version without it:
//   typst compile source/exercise-sheet-12.typ pdf/exercise-sheet-12-no-answers.pdf --root . --input answers=false
// ─────────────────────────────────────────────────────────────────────────────

#let course          = "Computer Science"
#let level           = "Gymnasium Muttenz"
#let term            = "2026-27"
#let lesson-num = "12"
#let sheet-type = "Solutions"
#let sheet-title = "Logic Gates"

#let show-answers = true

// ── Page setup ────────────────────────────────────────────────────────────────
#set page(
  paper: "a4",
  margin: (top: 2.8cm, bottom: 2.5cm, left: 2.5cm, right: 2.5cm),
  header: context {
    set text(size: 9pt, fill: rgb("#999999"))
    grid(
      columns: (1fr, 1fr),
      align(left,  [#sheet-type — Lesson #lesson-num]),
      align(right, [#course — #level]),
    )
    line(length: 100%, stroke: 0.4pt + rgb("#999999"))
  },
  footer: context {
    set text(size: 9pt, fill: rgb("#999999"))
    align(center, counter(page).display("1"))
  },
)

// ── Heading styles ────────────────────────────────────────────────────────────
#show heading.where(level: 1): it => {
  v(1.2em)
  text(size: 11pt, weight: "bold", fill: rgb("#111111"), upper(it.body))
  v(0.15em)
  line(length: 100%, stroke: 1pt + rgb("#2E6DA4"))
  v(0.5em)
}

#show heading.where(level: 2): it => {
  v(0.6em)
  text(size: 11pt, weight: "bold", fill: rgb("#111111"), it.body)
  v(0.2em)
}

// ── Import shared styles and components ───────────────────────────────────────
#import "../cs-style.typ": *
#import "../gates.typ": gate, circuit, gate-at, wire, junction, node

// ── Extra components ──────────────────────────────────────────────────────────
#let mc-option(label, body) = {
  grid(
    columns: (1.6em, 1fr),
    column-gutter: 4pt,
    align(top + left,
      box(width: 1em, height: 1em, stroke: 0.8pt + rgb("#111111"), radius: 50%)
    ),
    align(top + left)[*#label* #h(0.4em) #body],
  )
  v(0.25em)
}

// Two-column grid of short conversion tasks
#let tasks(..items) = grid(
  columns: (1fr, 1fr),
  column-gutter: 16pt,
  row-gutter: 1.1em,
  ..items.pos(),
)

// Standard table look
#let stdtable(columns, header, ..cells) = table(
  columns: columns,
  stroke: none,
  fill: (_, row) => if row == 0 { primary } else if calc.odd(row) { light } else { white },
  inset: 8pt,
  align: center,
  table.header(..header.map(h => text(size: 9pt, weight: "bold", fill: white, h))),
  ..cells,
)

// Table with visible cells to write in
#let writetable(columns, header, ..cells) = table(
  columns: columns,
  stroke: 0.5pt + rgb("#CCCCCC"),
  inset: 8pt,
  align: center,
  table.header(..header.map(h => text(size: 9pt, weight: "bold", h))),
  ..cells,
)

// ─────────────────────────────────────────────────────────────────────────────
// CONTENT
// ─────────────────────────────────────────────────────────────────────────────

#let gate-fn = (
  "AND":  (a, b) => a * b,
  "OR":   (a, b) => calc.max(a, b),
  "XOR":  (a, b) => calc.rem(a + b, 2),
  "NAND": (a, b) => 1 - a * b,
  "NOR":  (a, b) => 1 - calc.max(a, b),
  "XNOR": (a, b) => 1 - calc.rem(a + b, 2),
)

// Truth table to fill in. `outputs`: list of output values, or none for
// blank output cells. `kind` may be "NOT" (one input) or a 2-input gate.
#let tt(inputs: 2, outputs: none, out-label: [Y]) = {
  let combos = if inputs == 1 { ((0,), (1,)) } else if inputs == 2 {
    ((0, 0), (0, 1), (1, 0), (1, 1))
  } else {
    range(8).map(n => (calc.quo(n, 4), calc.rem(calc.quo(n, 2), 2), calc.rem(n, 2)))
  }
  let names = ([A], [B], [C]).slice(0, inputs)
  let cells = ()
  for (i, combo) in combos.enumerate() {
    cells += combo.map(v => [#v])
    cells.push(if outputs == none { [] } else { [#outputs.at(i)] })
  }
  table(
    columns: (2.2em,) * inputs + (2.6em,),
    stroke: 0.5pt + rgb("#CCCCCC"),
    inset: 5pt,
    align: center,
    fill: (col, row) => if row == 0 { light } else { white },
    table.header(..(names + (out-label,)).map(h => text(size: 9pt, weight: "bold", h))),
    ..cells,
  )
}

// Truth table for a circuit: inputs (2 or 3) plus extra columns.
// `values`: one array per extra column (top to bottom), or none for blanks.
#let ctable(inputs: 2, cols: ([C], [Q]), values: none) = {
  let combos = if inputs == 2 { ((0, 0), (0, 1), (1, 0), (1, 1)) } else {
    range(8).map(n => (calc.quo(n, 4), calc.rem(calc.quo(n, 2), 2), calc.rem(n, 2)))
  }
  let names = ([A], [B], [C]).slice(0, inputs)
  let cells = ()
  for (i, combo) in combos.enumerate() {
    cells += combo.map(v => [#v])
    for j in range(cols.len()) {
      cells.push(if values == none { [] } else { [#values.at(j).at(i)] })
    }
  }
  table(
    columns: (2.4em,) * inputs + (3.2em,) * cols.len(),
    stroke: 0.5pt + rgb("#CCCCCC"),
    inset: 5pt,
    align: center,
    fill: (col, row) => if row == 0 { light } else { white },
    table.header(..(names + cols).map(h => text(size: 9pt, weight: "bold", h))),
    ..cells,
  )
}

// Circuit diagrams (layouts generated and checked separately)
#let circ-c1 = circuit(200pt, 44pt, {
  gate-at("AND", 24pt, 8pt)
  gate-at("NOT", 104pt, 8pt)
  wire((10pt, 15pt), (24pt, 15pt))
  wire((10pt, 29pt), (24pt, 29pt))
  wire((84pt, 22pt), (104pt, 22pt))
  wire((159.2pt, 22pt), (175.2pt, 22pt))
  node(0pt, 9.5pt, [A])
  node(0pt, 23.5pt, [B])
  node(90pt, 8pt, [C])
  node(178.2pt, 16.5pt, [Q])
})

#let circ-c2 = circuit(200pt, 50pt, {
  gate-at("NOT", 24pt, 0pt)
  gate-at("OR", 104pt, 14pt)
  wire((10pt, 14pt), (24pt, 14pt))
  wire((10pt, 35pt), (104pt, 35pt))
  wire((79.2pt, 14pt), (92pt, 14pt), (92pt, 21pt), (104pt, 21pt))
  wire((164pt, 28pt), (180pt, 28pt))
  node(0pt, 8.5pt, [A])
  node(0pt, 29.5pt, [B])
  node(82.2pt, 0pt, [C])
  node(183pt, 22.5pt, [Q])
})

#let circ-c3 = circuit(260pt, 80pt, {
  gate-at("XOR", 60pt, 0pt)
  gate-at("AND", 60pt, 44pt)
  gate-at("OR", 160pt, 22pt)
  wire((10pt, 7pt), (60pt, 7pt))
  wire((30pt, 7pt), (30pt, 51pt), (60pt, 51pt))
  wire((10pt, 21pt), (60pt, 21pt))
  wire((42pt, 21pt), (42pt, 65pt), (60pt, 65pt))
  wire((126pt, 14pt), (145pt, 14pt), (145pt, 29pt), (160pt, 29pt))
  wire((120pt, 58pt), (145pt, 58pt), (145pt, 43pt), (160pt, 43pt))
  wire((220pt, 36pt), (236pt, 36pt))
  junction(30pt, 7pt)
  junction(42pt, 21pt)
  node(0pt, 1.5pt, [A])
  node(0pt, 15.5pt, [B])
  node(129pt, 0pt, [C])
  node(123pt, 61pt, [D])
  node(239pt, 30.5pt, [Q])
})

#let circ-c4 = circuit(240pt, 52pt, {
  gate-at("OR", 40pt, 0pt)
  gate-at("AND", 130pt, 21pt)
  wire((10pt, 7pt), (40pt, 7pt))
  wire((10pt, 21pt), (40pt, 21pt))
  wire((10pt, 42pt), (130pt, 42pt))
  wire((100pt, 14pt), (115pt, 14pt), (115pt, 28pt), (130pt, 28pt))
  wire((190pt, 35pt), (206pt, 35pt))
  node(0pt, 1.5pt, [A])
  node(0pt, 15.5pt, [B])
  node(0pt, 36.5pt, [C])
  node(103pt, 0pt, [D])
  node(209pt, 29.5pt, [Q])
})

#let circ-c5 = circuit(260pt, 80pt, {
  gate-at("NAND", 60pt, 0pt)
  gate-at("OR", 60pt, 44pt)
  gate-at("AND", 160pt, 22pt)
  wire((10pt, 7pt), (60pt, 7pt))
  wire((30pt, 7pt), (30pt, 51pt), (60pt, 51pt))
  wire((10pt, 21pt), (60pt, 21pt))
  wire((42pt, 21pt), (42pt, 65pt), (60pt, 65pt))
  wire((126pt, 14pt), (145pt, 14pt), (145pt, 29pt), (160pt, 29pt))
  wire((120pt, 58pt), (145pt, 58pt), (145pt, 43pt), (160pt, 43pt))
  wire((220pt, 36pt), (236pt, 36pt))
  junction(30pt, 7pt)
  junction(42pt, 21pt)
  node(0pt, 1.5pt, [A])
  node(0pt, 15.5pt, [B])
  node(129pt, 0pt, [C])
  node(123pt, 61pt, [D])
  node(239pt, 30.5pt, [Q])
})

#let circ-c6 = circuit(200pt, 50pt, {
  gate-at("NOT", 24pt, 0pt)
  gate-at("AND", 104pt, 14pt)
  wire((10pt, 14pt), (24pt, 14pt))
  wire((10pt, 35pt), (104pt, 35pt))
  wire((79.2pt, 14pt), (92pt, 14pt), (92pt, 21pt), (104pt, 21pt))
  wire((164pt, 28pt), (180pt, 28pt))
  node(0pt, 8.5pt, [A])
  node(0pt, 29.5pt, [B])
  node(82.2pt, 0pt, [C])
  node(183pt, 22.5pt, [Q])
})

#let circ-seatbelt = circuit(200pt, 44pt, {
  gate-at("AND", 104pt, 0pt)
  gate-at("NOT", 24pt, 14pt)
  wire((10pt, 7pt), (104pt, 7pt))
  wire((10pt, 28pt), (24pt, 28pt))
  wire((79.2pt, 28pt), (92pt, 28pt), (92pt, 21pt), (104pt, 21pt))
  wire((164pt, 14pt), (180pt, 14pt))
  node(0pt, 1.5pt, [A])
  node(0pt, 22.5pt, [B])
  node(77.2pt, 31pt, [D])
  node(183pt, 8.5pt, [Y])
})

// Outputs of a 2-input gate in truth-table order
#let outs(kind) = ((0, 0), (0, 1), (1, 0), (1, 1)).map(((a, b)) => gate-fn.at(kind)(a, b))

#{
  text(size: 18pt, weight: "bold", fill: primary)[#sheet-title]
  v(0.1em)
  text(size: 11pt, fill: muted)[#sheet-type — Lesson #lesson-num]
  v(0.3em)
  line(length: 100%, stroke: 1pt + accent)
  v(0.8em)
}

// ─────────────────────────────────────────────────────────────────────────────
// ANSWER KEY
// ─────────────────────────────────────────────────────────────────────────────

#if show-answers [
= Answers

== Part 1 — Recognize the Symbols

1 XOR #h(1.5em) 2 AND #h(1.5em) 3 NOR #h(1.5em) 4 NOT #h(1.5em)
5 OR #h(1.5em) 6 NAND

== Part 2 — Truth Tables

*Complete the truth tables* (outputs for A, B = 00, 01, 10, 11)

#grid(
  columns: (1fr,) * 3,
  row-gutter: 1.2em,
  align: center,
  ..("AND", "OR", "XOR", "NAND", "NOR").map(k => [*#k* \ #tt(outputs: outs(k))]),
  [*NOT* \ #tt(inputs: 1, outputs: (1, 0))],
)

#v(0.4em)
*Mystery gates:* a) NOR #h(1.5em) b) XOR #h(1.5em) c) NAND

== Part 3 — What Comes Out?

*Find the output:* 1, 0, 0, 1, 0, 1, 1, 0

*Find the inputs*
+ (1, 1)
+ (0, 0)
+ (0, 1) and (1, 0)
+ (1, 1)
+ (0, 1), (1, 0), and (1, 1)

== Part 4 — Logic in Everyday Life

*Which gate?*
+ OR (A: window open, B: door open, Y: alarm)
+ AND (A: coin inserted, B: button pressed, Y: drink)
+ XOR (A, B: the two switches, Y: light)
+ NOR
+ NAND

*Two gates:* B goes through a NOT gate first ("belt *not* fastened").
Its output $D$ and $A$ go into an AND gate: $Y = A and not B$.

#align(center, circ-seatbelt)

== Part 5 — Boolean Expressions

a) AND: $A and B$ #h(1em) OR: $A or B$ #h(1em) XOR: $A xor B$ #h(1em)
NOT: $not A$ #h(1em) NAND: $not (A and B)$ #h(1em) NOR: $not (A or B)$

b) 1. 0 #h(1.2em) 2. 1 #h(1.2em) 3. 0 #h(1.2em) 4. 1 #h(1.2em) 5. 0
#h(1.2em) 6. 1 (because $not 1 = 0$, and $0 or 1 = 1$) #h(1.2em) 7. 1
#h(1.2em) 8. 1

== Part 6 — Circuits

#grid(
  columns: (1fr, 1fr),
  row-gutter: 1.2em,
  align: center,
  [*a)* \ #ctable(values: ((0, 0, 0, 1), (1, 1, 1, 0)))],
  [*b)* \ #ctable(values: ((1, 1, 0, 0), (1, 1, 0, 1)))],
  [*Two gates, one result* \ #ctable(cols: ([C], [D], [Q]), values: ((0, 1, 1, 0), (0, 0, 0, 1), (0, 1, 1, 1)))],
)

#v(0.3em)
*Two gates, one result:* b) OR.

*From circuit to expression:* a) $Q = not (A and B)$ (a NAND gate)
#h(1em) b) $Q = not A or B$ #h(1em) c) $Q = (A xor B) or (A and B)$

*From expression to circuit:*

#grid(columns: (1fr, auto), align: horizon,
  circ-c6, ctable(values: ((1, 1, 0, 0), (0, 1, 0, 0))))

*Three inputs:* $Q = 1$ for $A B C$ = 011, 101, and 111, that is when
$C = 1$ and at least one of $A$, $B$ is 1.

#align(center, ctable(inputs: 3, cols: ([D], [Q]),
  values: ((0, 0, 1, 1, 1, 1, 1, 1), (0, 0, 0, 1, 0, 1, 0, 1))))

*A gate in disguise:* XOR.

#align(center, ctable(cols: ([C], [D], [Q]),
  values: ((1, 1, 1, 0), (0, 1, 1, 1), (0, 1, 1, 0))))

== Part 7 — More Inputs

#grid(
  columns: (1fr, 1fr),
  align: center,
  [*AND* (3 inputs) \ #tt(inputs: 3, outputs: (0, 0, 0, 0, 0, 0, 0, 1))],
  [*OR* (3 inputs) \ #tt(inputs: 3, outputs: (0, 1, 1, 1, 1, 1, 1, 1))],
)

AND: 1 row (only 111). OR: 7 rows (all except 000).

*Equal or not?* XNOR. Its outputs are 1, 0, 0, 1.

#align(center, gate("XNOR"))

== Part 8 — Thinking Further

+ 16. The output column has 4 bits, and there are $2^4 = 16$ different
  4-bit patterns.
+ A NOT gate: $A = 0$ gives $not (0 and 0) = 1$, $A = 1$ gives
  $not (1 and 1) = 0$.
+ *AND:* a NAND followed by a second NAND used as NOT (both inputs
  connected). The two inversions cancel: $not not (A and B) = A and B$. \
  *OR:* invert A and B with one NAND each (used as NOT), then feed both
  into a third NAND: $not (not A and not B) = A or B$. You can check
  this with a truth table: the result is 0 only when $A = B = 0$.
]
