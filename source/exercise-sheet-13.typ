// ─────────────────────────────────────────────────────────────────────────────
// Exercise Sheet — Lesson 13: The Half-Adder and Revision
//
// The answer key on the last pages is included by default so students can
// check their own work. To compile a version without it:
//   typst compile source/exercise-sheet-13.typ pdf/exercise-sheet-13-no-answers.pdf --root . --input answers=false
// ─────────────────────────────────────────────────────────────────────────────

#let course          = "Computer Science"
#let level           = "Gymnasium Muttenz"
#let term            = "2026-27"
#let lesson-num = "13"
#let sheet-type = "Exercise Sheet"
#let sheet-title = "The Half-Adder and Revision"

#let show-answers = sys.inputs.at("answers", default: "true") != "false"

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
#import "../gates.typ": gate, circuit, gate-at, wire, junction, node, iec-box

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

// Truth table for a circuit: inputs plus extra columns.
// `values`: one array per extra column (top to bottom), or none for blanks.
#let ctable(names: ([A], [B]), cols: ([C], [Q]), values: none) = {
  let n = names.len()
  let combos = range(calc.pow(2, n)).map(k =>
    range(n).map(j => calc.rem(calc.quo(k, calc.pow(2, n - 1 - j)), 2)))
  let cells = ()
  for (i, combo) in combos.enumerate() {
    cells += combo.map(v => [#v])
    for j in range(cols.len()) {
      cells.push(if values == none { [] } else { [#values.at(j).at(i)] })
    }
  }
  table(
    columns: (2.6em,) * n + (3.2em,) * cols.len(),
    stroke: 0.5pt + rgb("#CCCCCC"),
    inset: 5pt,
    align: center,
    fill: (col, row) => if row == 0 { light } else { white },
    table.header(..(names + cols).map(h => text(size: 9pt, weight: "bold", h))),
    ..cells,
  )
}

// Circuit diagrams (layouts generated and checked separately)
#let circ-ha = circuit(180pt, 76pt, {
  gate-at("XOR", 60pt, 0pt)
  gate-at("AND", 60pt, 44pt)
  wire((10pt, 7pt), (60pt, 7pt))
  wire((30pt, 7pt), (30pt, 51pt), (60pt, 51pt))
  wire((10pt, 21pt), (60pt, 21pt))
  wire((42pt, 21pt), (42pt, 65pt), (60pt, 65pt))
  wire((126pt, 14pt), (142pt, 14pt))
  wire((120pt, 58pt), (136pt, 58pt))
  junction(30pt, 7pt)
  junction(42pt, 21pt)
  node(0pt, 1.5pt, [A])
  node(0pt, 15.5pt, [B])
  node(145pt, 8.5pt, [S])
  node(139pt, 52.5pt, [C])
})

#let circ-hasym = circuit(130pt, 48pt, {
  iec-box(40pt, 0pt, width: 56pt, height: 48pt, title: [HA], inputs: ([A], [B]), outputs: ([S], [C]))
  wire((10pt, 16pt), (40pt, 16pt))
  wire((10pt, 32pt), (40pt, 32pt))
  wire((96pt, 16pt), (112pt, 16pt))
  wire((96pt, 32pt), (112pt, 32pt))
  node(0pt, 10.5pt, [A])
  node(0pt, 26.5pt, [B])
  node(115pt, 10.5pt, [S])
  node(115pt, 26.5pt, [C])
})

#let circ-fa = circuit(300pt, 96pt, {
  iec-box(40pt, 24pt, width: 56pt, height: 48pt, title: [HA], inputs: ([A], [B]), outputs: ([S], [C]))
  iec-box(130pt, 14pt, width: 56pt, height: 48pt, title: [HA], inputs: ([A], [B]), outputs: ([S], [C]))
  gate-at("OR", 200pt, 52pt)
  wire((22pt, 12pt), (118pt, 12pt), (118pt, 30pt), (130pt, 30pt))
  wire((10pt, 40pt), (40pt, 40pt))
  wire((10pt, 56pt), (40pt, 56pt))
  wire((96pt, 40pt), (110pt, 40pt), (110pt, 46pt), (130pt, 46pt))
  wire((96pt, 56pt), (104pt, 56pt), (104pt, 73pt), (200pt, 73pt))
  wire((186pt, 46pt), (193pt, 46pt), (193pt, 59pt), (200pt, 59pt))
  wire((186pt, 30pt), (276pt, 30pt))
  wire((260pt, 66pt), (276pt, 66pt))
  node(0pt, 6.5pt, [$C_"in"$])
  node(0pt, 34.5pt, [A])
  node(0pt, 50.5pt, [B])
  node(279pt, 24.5pt, [S])
  node(279pt, 60.5pt, [$C_"out"$])
  node(98pt, 27pt, [$S_1$])
  node(98pt, 58pt, [$C_1$])
  node(188pt, 48pt, [$C_2$])
})

#let circ-rev = circuit(230pt, 52pt, {
  gate-at("AND", 40pt, 0pt)
  gate-at("XOR", 130pt, 21pt)
  wire((10pt, 7pt), (40pt, 7pt))
  wire((10pt, 21pt), (40pt, 21pt))
  wire((10pt, 42pt), (130pt, 42pt))
  wire((100pt, 14pt), (115pt, 14pt), (115pt, 28pt), (130pt, 28pt))
  wire((196pt, 35pt), (212pt, 35pt))
  node(0pt, 1.5pt, [A])
  node(0pt, 15.5pt, [B])
  node(0pt, 36.5pt, [C])
  node(103pt, 0pt, [D])
  node(215pt, 29.5pt, [Q])
})

#{
  text(size: 18pt, weight: "bold", fill: primary)[#sheet-title]
  v(0.1em)
  text(size: 11pt, fill: muted)[#sheet-type — Lesson #lesson-num]
  v(0.3em)
  line(length: 100%, stroke: 1pt + accent)
  v(0.8em)
}

#tier-legend

#v(0.5em)

#note(
  "How to use this sheet",
  [Part A practices the half-adder. Part B is a revision for the test:
   it covers all four lessons and is built like a real test, with
   points. Try Part B in about 40 minutes without your notes, using
   only the ASCII table. Then check your answers and note which topics
   you still need to practice.],
)

= Part A — The Half-Adder #h(1fr) #tier-core

#block(breakable: false)[
#exercise(title: "Truth table")[
  Complete the truth table of a half-adder from memory. Then write down
  which gate produces each output column.

  #v(0.4em)
  #grid(columns: (auto, 1fr), column-gutter: 2em, align: horizon,
    ctable(cols: ([C], [S])),
    [
      $S$ is produced by: #blank(width: 6em) \
      #v(0.8em)
      $C$ is produced by: #blank(width: 6em)
    ],
  )
]
]

#exercise(title: "Draw it")[
  Draw the half-adder as a circuit with two gates, and as a short
  symbol. Label the inputs $A$, $B$ and the outputs $S$, $C$.
  #answer-space(lines: 6)
]

#exercise(title: "Use it")[
  #align(center, circ-hasym)

  #v(0.3em)
  #text(weight: "bold")[a)] What are $S$ and $C$ for $A = 1$, $B = 1$?
  Read $C S$ as a binary number. Which addition has the half-adder just
  done?
  #answer-space(lines: 2)

  #text(weight: "bold")[b)] A friend says: "The half-adder can calculate
  $1 + 1 + 1$." Explain why this is not true.
  #answer-space(lines: 2)
]

#block(breakable: false)[
#exercise(title: "The full adder")[
  #tier-extension #h(0.5em) Use the full adder from the lesson notes
  (two half-adders and an OR gate). Complete the truth table.

  #v(0.4em)
  #align(center, ctable(names: ([A], [B], [$C_"in"$]),
    cols: ([$S_1$], [$C_1$], [$C_2$], [S], [$C_"out"$])))

  #v(0.4em)
  Check two rows of your table by adding $A + B + C_"in"$ in decimal.
]
]

#exercise(title: "Adding four bits")[
  #tier-challenge #h(0.5em) A 4-bit adder adds $0110_2 + 0011_2$ column
  by column, from right to left. Complete the table. The carry out of
  each column is the carry into the next column.

  #v(0.4em)
  #align(center,
    writetable(
      (auto, 5em, 5em, 5em, 5em),
      ([Column], [3 (left)], [2], [1], [0 (right)]),
      [A], [0], [1], [1], [0],
      [B], [0], [0], [1], [1],
      [Carry in], [], [], [], [0],
      [Sum bit S], [], [], [], [],
      [Carry out], [], [], [], [],
    )
  )

  #v(0.4em)
  Result: #blank(width: 6em) #h(1em) Check in decimal: #blank(width: 8em)
]

#pagebreak()

= Part B — Revision #h(1fr) #tier-core

#exercise(title: "Binary and hexadecimal", points: 10, breakable: true)[
  #text(weight: "bold")[a)] Convert $10110101_2$ to decimal and to hex. #h(1fr) (2 P.)
  #answer-space(lines: 2)

  #text(weight: "bold")[b)] Write 77 as an 8-bit binary number and in hex. #h(1fr) (2 P.)
  #answer-space(lines: 2)

  #text(weight: "bold")[c)] Calculate $01011011_2 + 00110110_2$ in binary.
  Check your result in decimal. #h(1fr) (3 P.)
  #answer-space(lines: 3)

  #text(weight: "bold")[d)] Calculate $11000000_2 + 01000001_2$ in 8 bits.
  Which value is stored? Explain what happened. #h(1fr) (3 P.)
  #answer-space(lines: 3)
]

#exercise(title: "Data and text", points: 7, breakable: true)[
  #text(weight: "bold")[a)] A file contains the two bytes `48 69` (hex).
  What do they mean as ASCII text? What do they mean as two numbers in
  decimal? Use this example to explain the difference between data and
  information. #h(1fr) (3 P.)
  #answer-space(lines: 3)

  #text(weight: "bold")[b)] Encode the word `Gym` in ASCII, in hex. #h(1fr) (2 P.)
  #answer-space(lines: 1)

  #text(weight: "bold")[c)] How many bytes does `Café` need in UTF-8? A
  program shows it as `CafÃ©`. Explain why. #h(1fr) (2 P.)
  #answer-space(lines: 2)
]

#exercise(title: "Images and colors", points: 9, breakable: true)[
  #text(weight: "bold")[a)] Calculate the uncompressed size of an image
  with 1024 × 768 pixels and 24-bit color, in bytes and in MB. #h(1fr) (2 P.)
  #answer-space(lines: 2)

  #text(weight: "bold")[b)] How many colors are possible with 12 bits
  per pixel? #h(1fr) (1 P.)
  #answer-space(lines: 1)

  #text(weight: "bold")[c)] Give the RGB values of `#00FFFF` and name the
  color. #h(1fr) (2 P.)
  #answer-space(lines: 1)

  #text(weight: "bold")[d)] Which two inks does a printer mix to print
  blue? #h(1fr) (1 P.)
  #answer-space(lines: 1)

  #text(weight: "bold")[e)] Explain why a screen uses RGB but a printer
  uses CMYK. #h(1fr) (3 P.)
  #answer-space(lines: 3)
]

#exercise(title: "Gates and circuits", points: 10, breakable: true)[
  #text(weight: "bold")[a)] Name these gates. #h(1fr) (3 P.)

  #v(0.4em)
  #grid(
    columns: (1fr, 1fr, 1fr),
    align: center,
    ..("NAND", "XOR", "NOR").enumerate().map(((i, k)) => [
      #text(weight: "bold")[#(i + 1).] #h(0.5em) #gate(k, a: "", b: "", y: "") \
      #v(0.3em) #blank(width: 6em)
    ])
  )

  #v(0.6em)
  #text(weight: "bold")[b)] Complete the truth table of this circuit. #h(1fr) (4 P.)

  #v(0.3em)
  #grid(columns: (1fr, auto), align: horizon, column-gutter: 1em,
    circ-rev, ctable(names: ([A], [B], [C]), cols: ([D], [Q])))

  #v(0.4em)
  #text(weight: "bold")[c)] Write $Q$ as a Boolean expression. #h(1fr) (1 P.)
  #answer-space(lines: 1)

  #text(weight: "bold")[d)] Which two gates make up a half-adder? Which
  output does each gate produce? #h(1fr) (2 P.)
  #answer-space(lines: 2)
]

#align(right, text(weight: "bold")[Total: 36 points])

// ─────────────────────────────────────────────────────────────────────────────
// ANSWER KEY
// ─────────────────────────────────────────────────────────────────────────────

#if show-answers [
#pagebreak()

= Answers

== Part A — The Half-Adder

*Truth table*

#grid(columns: (auto, 1fr), column-gutter: 2em, align: horizon,
  ctable(cols: ([C], [S]), values: ((0, 0, 0, 1), (0, 1, 1, 0))),
  [$S$: XOR gate \ $C$: AND gate],
)

*Draw it*

#grid(columns: (1fr, 1fr), align: horizon + center, circ-ha, circ-hasym)

*Use it*
+ $S = 0$, $C = 1$, so $C S = 10_2 = 2$: the half-adder has calculated
  $1 + 1 = 2$.
+ A half-adder has only two inputs, so it can only add two bits. To add
  three bits (two digits and a carry), you need a full adder.

*The full adder*

#align(center, ctable(names: ([A], [B], [$C_"in"$]),
  cols: ([$S_1$], [$C_1$], [$C_2$], [S], [$C_"out"$]),
  values: (
    (0, 0, 1, 1, 1, 1, 0, 0),
    (0, 0, 0, 0, 0, 0, 1, 1),
    (0, 0, 0, 1, 0, 1, 0, 0),
    (0, 1, 1, 0, 1, 0, 0, 1),
    (0, 0, 0, 1, 0, 1, 1, 1),
  )))

#v(0.3em)
For example, row 1, 1, 0: $1 + 1 + 0 = 2 = 10_2$, so $C_"out" = 1$,
$S = 0$ #sym.checkmark

*Adding four bits*

#align(center,
  stdtable(
    (auto,) * 5,
    ([Column], [3 (left)], [2], [1], [0 (right)]),
    [A], [0], [1], [1], [0],
    [B], [0], [0], [1], [1],
    [Carry in], [1], [1], [0], [0],
    [Sum bit S], [1], [0], [0], [1],
    [Carry out], [0], [1], [1], [0],
  )
)

#v(0.3em)
Result: $1001_2 = 9$, and $6 + 3 = 9$ #sym.checkmark

== Part B — Revision

*Binary and hexadecimal*
+ $128 + 32 + 16 + 4 + 1 = 181$; in hex: $1011#h(0.2em)0101_2 = "B5"_(16)$.
+ $77 = 64 + 8 + 4 + 1 = 01001101_2 = "4D"_(16)$.
+ $10010001_2$. Check: $91 + 54 = 145 = 128 + 16 + 1$ #sym.checkmark
+ $192 + 65 = 257$ needs 9 bits. The 9th bit is lost, and
  $00000001_2 = 1$ is stored. This is an overflow.

*Data and text*
+ As ASCII: `Hi`. As numbers: 72 and 105. The data (the two bytes) is
  the same in both cases. The information depends on the rules we use to
  interpret the data.
+ `G` = 47, `y` = 79, `m` = 6D, so `47 79 6D`.
+ 5 bytes: `C`, `a`, `f` need 1 byte each, `é` needs 2. The two bytes of
  `é` were read as two separate characters (with the wrong encoding
  rules), which shows `Ã©`.

*Images and colors*
+ $1024 times 768 times 3 = 2#h(0.15em)359#h(0.15em)296$ bytes, about
  2.4 MB.
+ $2^12 = 4096$ colors.
+ (0, 255, 255): cyan.
+ Cyan and magenta.
+ A screen produces light: it starts from black and adds red, green, and
  blue light (additive). Paper reflects light; inks absorb parts of it,
  so printing starts from white and takes colors away (subtractive).
  Cyan, magenta, and yellow each absorb one of red, green, and blue.

*Gates and circuits*

a) 1. NAND #h(1.5em) 2. XOR #h(1.5em) 3. NOR

b)
#align(center, ctable(names: ([A], [B], [C]), cols: ([D], [Q]),
  values: ((0, 0, 0, 0, 0, 0, 1, 1), (0, 1, 0, 1, 0, 1, 1, 0))))

c) $Q = (A and B) xor C$

d) XOR produces the sum bit $S$, AND produces the carry bit $C$.

#v(0.5em)
#stdtable(
  (auto, auto, auto),
  ([Points], [Grade (points / 36 × 5 + 1)], [What to do]),
  [30–36], [5.2–6], [You are well prepared.],
  [22–29], [4.1–5], [Practice the exercises you got wrong.],
  [below 22], [below 4], [Go through the lesson notes again and redo the exercise sheets.],
)
]
