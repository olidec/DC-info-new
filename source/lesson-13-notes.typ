// ─────────────────────────────────────────────────────────────────────────────
// Lesson 13 — The Half-Adder
// Session 5 of the Computer Basics unit (before the encoding/binary/gates test)
// ─────────────────────────────────────────────────────────────────────────────

#let course          = "Computer Science"
#let level           = "Gymnasium Muttenz"
#let term            = "2026-27"
#let lesson-title    = "The Half-Adder"
#let lesson-subtitle = "How a computer adds with logic gates"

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
#import "../gates.typ": gate, circuit, gate-at, wire, junction, node, iec-box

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
  [Explain what a half-adder does.],
  [Write down the truth table of a half-adder.],
  [Build a half-adder from an XOR gate and an AND gate.],
  [Recognize the short symbol of a half-adder.],
)

= Adding Two Bits #h(1fr) #tier-core

In Lesson 10 you added binary numbers in columns. In the rightmost
column, you add two single bits. There are only four possibilities:

#align(center,
  stdtable(
    (auto, auto, auto),
    ([Sum], [Result in binary], [Write down … carry …]),
    [$0 + 0$], [$00_2$], [0, carry 0],
    [$0 + 1$], [$01_2$], [1, carry 0],
    [$1 + 0$], [$01_2$], [1, carry 0],
    [$1 + 1$], [$10_2$], [0, carry 1],
  )
)

#v(0.3em)

The result always has two bits: the *sum bit* $S$ (the digit you write
down) and the *carry bit* $C$ (the digit you carry over to the next
column). As a truth table:

#align(center,
  stdtable(
    (auto,) * 4,
    ([A], [B], [C (carry)], [S (sum)]),
    [0], [0], [0], [0],
    [0], [1], [0], [1],
    [1], [0], [0], [1],
    [1], [1], [1], [0],
  )
)

#v(0.3em)

#infobox(
  "Why C comes before S",
  [The carry is the more significant bit: read $C$ and $S$ together as a
   two-bit binary number and you get the result of the addition. For
   example, $1 + 1 = 10_2$: $C = 1$, $S = 0$.],
)

= Finding the Gates #h(1fr) #tier-core

Look at each output column on its own and compare it with the gates
from the last lesson:

- The column $S$ is 0, 1, 1, 0. That is exactly the truth table of
  *XOR*: $S = A xor B$.
- The column $C$ is 0, 0, 0, 1. That is exactly the truth table of
  *AND*: $C = A and B$.

So we only need two gates. Both inputs go to both gates:

#align(center, circ-ha)

This circuit is called a *half-adder*. It adds two bits and produces a
sum bit and a carry bit.

#check[
  + Which inputs give $C = 1$? Why does that make sense for an addition?
  + Use the circuit to add $1 + 0$. What are $S$ and $C$?
]

= The Short Symbol #h(1fr) #tier-core

Larger circuits contain many half-adders. Instead of drawing the two
gates every time, we use a box as a short symbol:

#align(center, circ-hasym)

#v(0.3em)

The box behaves *exactly* like the circuit with XOR and AND. The symbol
only hides the details. This idea is very important in computer
science: once a part works, we treat it as a building block and stop
worrying about what is inside.

= Why "Half"? #h(1fr) #tier-extension

When you add numbers with several digits, each column (except the
rightmost) has *three* bits to add: the two digits and the carry from
the column to the right. A half-adder only has two inputs, so it can
only do half of the job.

A *full adder* adds three bits: $A$, $B$, and a carry $C_"in"$ coming in
from the previous column. It can be built from two half-adders and an
OR gate:

#align(center, circ-fa)

#v(0.3em)

The first half-adder adds $A$ and $B$. The second one adds the carry
$C_"in"$ to that result. If either of the two half-adders produces a
carry, the OR gate passes it on as $C_"out"$.

#check[
  Add $1 + 1$ with a carry $C_"in" = 1$ in decimal. Then write down the
  values of $S_1$, $C_1$, $C_2$, $S$, and $C_"out"$ in the full adder.
]

= From Bits to a Processor #h(1fr) #tier-challenge

To add two 4-bit numbers, you need one adder for each column. The carry
output of each column is connected to the carry input of the next
column to the left.

+ How many full adders do you need to add two 8-bit numbers? Could the
  rightmost one be replaced by a half-adder? Why?
+ What happens to the carry output of the leftmost adder? Which idea
  from Lesson 10 does this explain?
+ Every processor contains such adders in its *arithmetic logic unit*
  (ALU). Estimate how many gates an 8-bit adder built from half-adders
  and OR gates needs.

= Summary

By the end of this lesson you should be able to:

#checklist(
  [Explain the sum bit and the carry bit of a binary addition.],
  [Write down the truth table of a half-adder.],
  [Explain why the half-adder consists of an XOR and an AND gate.],
  [Draw the half-adder as a circuit and as a short symbol.],
)

#pagebreak()

= Check Your Answers

*Check yourself 1*
+ Only $A = 1$, $B = 1$. In binary, $1 + 1 = 10_2$: this is the only
  sum that does not fit into one bit, so it is the only one with a
  carry.
+ $S = 1 xor 0 = 1$ and $C = 1 and 0 = 0$, so the result is
  $01_2 = 1$.

*Check yourself 2*

$1 + 1 + 1 = 3 = 11_2$. First half-adder: $S_1 = 1 xor 1 = 0$,
$C_1 = 1 and 1 = 1$. Second half-adder: $S = 0 xor 1 = 1$,
$C_2 = 0 and 1 = 0$. OR gate: $C_"out" = 1 or 0 = 1$. The result is
$C_"out" S = 11_2 = 3$ #sym.checkmark

*Challenge*
+ 8 adders. The rightmost column has no carry coming in, so a
  half-adder is enough there.
+ It does not fit into the 8 bits and is lost (or stored separately as
  a "carry flag"). This is exactly the overflow from Lesson 10.
+ 1 half-adder (2 gates) + 7 full adders (5 gates each: 2 half-adders
  and 1 OR) = $2 + 35 = 37$ gates.
