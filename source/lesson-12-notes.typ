// ─────────────────────────────────────────────────────────────────────────────
// Lesson 12 — Logic Gates
// Session 4 of the Computer Basics unit (before the encoding/binary/gates test)
// ─────────────────────────────────────────────────────────────────────────────

#let course          = "Computer Science"
#let level           = "Gymnasium Muttenz"
#let term            = "2026-27"
#let lesson-title    = "Logic Gates"
#let lesson-subtitle = "Computing with bits: NOT, AND, OR, XOR, NAND, NOR"

// ── Page setup ────────────────────────────────────────────────────────────────
#set page(
  paper: "a4",
  margin: (top: 2.8cm, bottom: 2.5cm, left: 2.5cm, right: 2.5cm),
  header: context {
    set text(size: 9pt, fill: rgb("#999999"))
    grid(
      columns: (1fr, 1fr),
      align(left,  [#lesson-title]),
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
#set heading(numbering: "1.1")

#show heading.where(level: 1): it => block(breakable: false)[
  #v(1.2em)
  #text(size: 11pt, weight: "bold", fill: rgb("#111111"),
    upper(numbering("1", ..counter(heading).at(it.location())) + "  ") + it.body
  )
  #v(0.15em)
  #line(length: 100%, stroke: 1pt + rgb("#2E6DA4"))
  #v(0.5em)
]

#show heading.where(level: 2): it => {
  v(0.8em)
  text(size: 11pt, weight: "bold", fill: rgb("#111111"),
    numbering("1.1", ..counter(heading).at(it.location())) + "  "
  )
  it.body
  v(0.3em)
}

#show heading.where(level: 3): it => {
  v(0.5em)
  text(size: 10pt, weight: "bold", fill: rgb("#999999"),
    numbering("1.1.1", ..counter(heading).at(it.location())) + "  "
  )
  text(size: 10pt, weight: "bold", fill: rgb("#999999"), it.body)
  v(0.2em)
}

// ── Import shared styles and components ───────────────────────────────────────
#import "../cs-style.typ": *
#import "../gates.typ": gate, circuit, gate-at, wire, junction, node

// ── Local components ──────────────────────────────────────────────────────────

// "Check yourself" box — short self-test; answers are at the end of the notes
#let check-counter = counter("check")
#let check(body) = {
  check-counter.step()
  block(
    width: 100%,
    breakable: false,
    stroke: (left: 1.5pt + accent),
    inset: (left: 12pt, right: 0pt, top: 6pt, bottom: 6pt),
    [
      #text(size: 10pt, weight: "bold", fill: accent)[
        Check yourself #context check-counter.display()
      ]
      #v(0.2em)
      #body
    ],
  )
  v(0.6em)
}

// Standard table look (matches the other lesson notes)
#let stdtable(columns, header, ..cells) = table(
  columns: columns,
  stroke: none,
  fill: (_, row) => if row == 0 { primary } else if calc.odd(row) { light } else { white },
  inset: 8pt,
  align: center,
  table.header(..header.map(h => text(size: 9pt, weight: "bold", fill: white, h))),
  ..cells,
)

// Gate functions, used to generate the truth tables (so they cannot contain typos)
#let gate-fn = (
  "AND":  (a, b) => a * b,
  "OR":   (a, b) => calc.max(a, b),
  "XOR":  (a, b) => calc.rem(a + b, 2),
  "NAND": (a, b) => 1 - a * b,
  "NOR":  (a, b) => 1 - calc.max(a, b),
  "XNOR": (a, b) => 1 - calc.rem(a + b, 2),
)

// Truth table for a gate ("NOT" and "BUFFER" have one input)
#let truth-table(kind) = {
  let rows = if kind == "NOT" {
    ((0, 1), (1, 0))
  } else if kind == "BUFFER" {
    ((0, 0), (1, 1))
  } else {
    ((0, 0), (0, 1), (1, 0), (1, 1)).map(((a, b)) => (a, b, gate-fn.at(kind)(a, b)))
  }
  let header = if kind in ("NOT", "BUFFER") { ([A], [Y]) } else { ([A], [B], [Y]) }
  table(
    columns: header.len(),
    stroke: none,
    inset: (x: 9pt, y: 5pt),
    align: center,
    fill: (col, row) => if row == 0 { primary } else if col == header.len() - 1 { light } else { white },
    table.header(..header.map(h => text(size: 9pt, weight: "bold", fill: white, h))),
    ..rows.flatten().map(v => [#v]),
  )
}

// One gate: symbol, truth table, and a short description side by side
#let gate-row(kind, body) = block(breakable: false, width: 100%,
  grid(
    columns: (9em, auto, 1fr),
    column-gutter: 1.6em,
    align: (center + horizon, center + horizon, left + horizon),
    gate(kind),
    truth-table(kind),
    body,
  )
)

// Worked example circuit (layout generated and checked separately)
#let circ-c0 = circuit(200pt, 44pt, {
  gate-at("OR", 24pt, 8pt)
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

// ── Title block ───────────────────────────────────────────────────────────────
#{
  text(size: 18pt, weight: "bold", fill: primary)[#lesson-title]
  v(0.1em)
  text(size: 11pt, fill: muted)[#lesson-subtitle]
  v(0.3em)
  line(length: 100%, stroke: 1pt + accent)
  v(0.8em)
}

// ─────────────────────────────────────────────────────────────────────────────
// CONTENT
// ─────────────────────────────────────────────────────────────────────────────

#tier-legend

#v(0.5em)

#goals(
  [Explain what a logic gate is.],
  [Recognize the symbols of NOT, AND, OR, XOR, NAND, and NOR.],
  [Write down the truth table of each of these gates from memory.],
  [Write the Boolean expression for each gate.],
  [Choose the right gate for an everyday situation.],
)

= From Bits to Logic #h(1fr) #tier-core

So far we have seen how a computer *stores* numbers, text, and images
as bits. But a computer also has to *compute* with bits: add numbers,
compare them, decide what to do next. All of this is done by tiny
circuits called *logic gates*.

A logic gate has one or two *inputs* and one *output*. Each input and
the output is a single bit: 0 (no voltage) or 1 (voltage). The gate
follows a fixed rule that decides the output from the inputs. A modern
processor contains billions of gates, each built from a few transistors.

== Truth tables

The rule of a gate is described in a *truth table*. It lists every
possible combination of inputs and the output for each one.

With 2 inputs there are $2^2 = 4$ combinations: 00, 01, 10, and 11.
We always write them in this order: it is just counting in binary,
as in Lesson 9.

#infobox(
  "Inputs and outputs",
  [We call the inputs $A$ and $B$ and the output $Y$. In the symbols,
   inputs come in on the left, the output leaves on the right.],
)

= The Basic Gates #h(1fr) #tier-core

== NOT

#gate-row("NOT")[
  The output is the *opposite* of the input. \
  Boolean expression: $Y = not A$ \
  NOT is also called an *inverter*. The small circle at the tip means
  "invert".
]

== AND

#gate-row("AND")[
  The output is 1 only if *both* inputs are 1. \
  Boolean expression: $Y = A and B$ \
  _Example:_ a lamp is connected to two switches one after the other.
  It only lights up if switch A *and* switch B are on.
]

== OR

#gate-row("OR")[
  The output is 1 if *at least one* input is 1. \
  Boolean expression: $Y = A or B$ \
  _Example:_ a doorbell rings if someone presses the button at the
  front door *or* the one at the back door (or both).
]

#check[
  + Which gate gives 1 for the inputs $A = 1$, $B = 0$: AND or OR?
  + For which inputs does an AND gate give 1? For which inputs does an
    OR gate give 0?
]

== XOR

#gate-row("XOR")[
  The output is 1 if the inputs are *different*, that is if exactly
  one input is 1. \
  Boolean expression: $Y = A xor B$ \
  XOR stands for "exclusive or": one or the other, but not both.
]

#infobox(
  "\"Or\" in everyday language",
  [When a waiter asks "tea or coffee?", you are expected to choose one,
   not both. That is XOR. When a sign says "students or teachers may
   enter", both may enter. That is OR. In computer science, "or" always
   means OR unless we say XOR.],
)

#infobox(
  "Example: the staircase light",
  [A staircase light can be switched at the bottom *and* at the top of
   the stairs. Flipping either switch changes the light. The light is
   on exactly when the two switches are in *different* positions. That
   is an XOR gate.],
)

== NAND and NOR

A small circle at the output means the output is *inverted*. NAND
("not and") is an AND gate followed by a NOT. NOR ("not or") is an OR
gate followed by a NOT.

#gate-row("NAND")[
  The output is 0 only if both inputs are 1. \
  Boolean expression: $Y = not (A and B)$ \
  Compare the output column with AND: every bit is flipped.
]

#gate-row("NOR")[
  The output is 1 only if both inputs are 0. \
  Boolean expression: $Y = not (A or B)$ \
  Compare the output column with OR: every bit is flipped.
]

#check[
  + What does a NAND gate output for $A = 1$, $B = 1$? And a NOR gate
    for $A = 0$, $B = 0$?
  + Which gate gives 1 for $A = 1$, $B = 1$ but 0 for $A = 1$, $B = 0$?
]

= All Gates at a Glance #h(1fr) #tier-core

This table is worth learning by heart. Each column is the output of one
gate for the four input combinations.

#align(center,
  table(
    columns: 8,
    stroke: none,
    inset: (x: 10pt, y: 6pt),
    align: center,
    fill: (col, row) => if row == 0 { primary } else if col < 2 { light } else { white },
    table.header(..([A], [B], [NOT A], [AND], [OR], [XOR], [NAND], [NOR]).map(
      h => text(size: 9pt, weight: "bold", fill: white, h))),
    ..((0, 0), (0, 1), (1, 0), (1, 1)).map(((a, b)) => (
      a, b, 1 - a,
      gate-fn.at("AND")(a, b), gate-fn.at("OR")(a, b), gate-fn.at("XOR")(a, b),
      gate-fn.at("NAND")(a, b), gate-fn.at("NOR")(a, b),
    )).flatten().map(v => [#v]),
  )
)

#v(0.3em)

#infobox(
  "A way to remember them",
  [*AND:* all inputs must be 1. #h(1em) *OR:* at least one input must
   be 1. #h(1em) *XOR:* the inputs must be different. \
   *NAND* and *NOR* are the same with the output flipped.],
)

#check[
  Without looking at the tables: for which gates is the output 1 when
  $A = 0$ and $B = 1$?
]

= Connecting Gates #h(1fr) #tier-core

Single gates can only do very simple things. Real circuits connect many
gates: the *output* of one gate becomes the *input* of the next. To keep
track, we give every wire between two gates a name, for example $C$ or
$D$.

*Example:*

#align(center, circ-c0)

The OR gate computes $C = A or B$. Then the NOT gate inverts $C$, so
$Q = not C = not (A or B)$.

== Truth tables for circuits

To find out what a circuit does, add a column for every *intermediate
signal* and fill in the table *from left to right*:

#steps(
  [Write down all input combinations (00, 01, 10, 11).],
  [Fill in the column of the first gate ($C$), using only the inputs.],
  [Fill in the next column ($Q$), using the columns you already have.],
)

#align(center,
  stdtable(
    (auto,) * 4,
    ([A], [B], [$C = A or B$], [$Q = not C$]),
    [0], [0], [0], [1],
    [0], [1], [1], [0],
    [1], [0], [1], [0],
    [1], [1], [1], [0],
  )
)

#v(0.3em)

Compare the $Q$ column with the overview table in Section 3: this circuit
behaves exactly like a NOR gate. That is no surprise: NOR means "NOT
OR".

#infobox(
  "Wires that split",
  [Sometimes one input goes to several gates. A *dot* on a wire shows
   where it splits: all branches carry the same signal. Two wires that
   cross *without* a dot are not connected.],
)

#check[
  In the example, replace the OR gate with an AND gate. Complete the
  truth table with the columns $C$ and $Q$. Which single gate does the
  circuit behave like now?
]

= More Gates and More Inputs #h(1fr) #tier-extension

Two more symbols appear in many diagrams:

#gate-row("XNOR")[
  XOR followed by NOT: the output is 1 if the inputs are *equal*. \
  Boolean expression: $Y = not (A xor B)$
]

#gate-row("BUFFER")[
  The output is the same as the input. A buffer does not change the
  bit, but it strengthens the electrical signal, which matters in long
  wires.
]

AND and OR gates can also have *three or more* inputs. A 3-input AND
gate outputs 1 only if all three inputs are 1. Its truth table has
$2^3 = 8$ rows: 000, 001, …, 111.

= How Many Gates Are There? #h(1fr) #tier-challenge

+ A truth table with two inputs has four rows. Each row can have the
  output 0 or 1. How many *different* truth tables (and therefore
  different 2-input gates) are possible?
+ NAND is called a *universal gate*: every other gate can be built from
  NAND gates alone. Connect both inputs of a NAND gate to the same
  signal $A$. Write down the truth table. Which gate have you built?
+ How could you build an AND gate from two NAND gates?

= Summary

By the end of this lesson you should be able to:

#checklist(
  [Explain what a logic gate and a truth table are.],
  [Draw and recognize the symbols for NOT, AND, OR, XOR, NAND, and NOR.],
  [Write down the truth table for each of these gates.],
  [Write the Boolean expression for each gate using $not$, $and$, $or$, $xor$.],
  [Explain the difference between OR and XOR with an example.],
  [Complete the truth table of a circuit with two or three gates.],
)

#pagebreak()

= Gate Symbols

#v(1em)

#let symbol-cell(kind) = align(center, stack(
  spacing: 0.8em,
  gate(kind, a: "", b: "", y: "", h: 40pt, w: 52pt, lead: 16pt),
  text(size: 11pt, kind),
))

#grid(
  columns: (1fr,) * 4,
  row-gutter: 3em,
  ..("AND", "OR", "BUFFER", "XOR", "NAND", "NOR", "NOT", "XNOR").map(symbol-cell),
)

#v(2em)

#infobox(
  "Reading the symbols",
  [Inputs come in on the left, the output leaves on the right. A small
   *circle* at the output means the output is inverted: NAND, NOR, NOT,
   and XNOR are AND, OR, BUFFER, and XOR with the output flipped. The
   extra curved line on the left marks the *exclusive* gates XOR and
   XNOR.],
)

#pagebreak()

= Check Your Answers

*Check yourself 1*
+ OR. AND needs both inputs to be 1.
+ AND gives 1 only for $A = 1$, $B = 1$. OR gives 0 only for
  $A = 0$, $B = 0$.

*Check yourself 2*
+ NAND: 0. NOR: 1.
+ AND (it is 1 only when both inputs are 1).

*Check yourself 3*

OR, XOR, and NAND. (AND and NOR give 0.)

*Check yourself 4*

#stdtable(
  (auto,) * 4,
  ([A], [B], [$C = A and B$], [$Q = not C$]),
  [0], [0], [0], [1],
  [0], [1], [0], [1],
  [1], [0], [0], [1],
  [1], [1], [1], [0],
)

#v(0.3em)
The circuit behaves like a NAND gate.

*Challenge*
+ $2^4 = 16$ different gates. (The output column has four bits, and
  there are 16 four-bit patterns.)
+ $A = 0$ gives $Y = not (0 and 0) = 1$; $A = 1$ gives
  $Y = not (1 and 1) = 0$. This is a NOT gate.
+ The first NAND computes $not (A and B)$. Connect its output to both
  inputs of a second NAND, which works as a NOT gate (see b). The two
  NOTs cancel out, and you get $A and B$.
