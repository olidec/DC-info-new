// ─────────────────────────────────────────────────────────────────────────────
// Solutions — Lesson 10: Hexadecimal, Binary Arithmetic, and Text
//
// The answer key on the last pages is included by default so students can
// check their own work. To compile a version without it:
//   typst compile source/exercise-sheet-10.typ pdf/exercise-sheet-10-no-answers.pdf --root . --input answers=false
// ─────────────────────────────────────────────────────────────────────────────

#let course          = "Computer Science"
#let level           = "Gymnasium Muttenz"
#let term            = "2026-27"
#let lesson-num = "10"
#let sheet-type = "Solutions"
#let sheet-title = "Hexadecimal, Binary Arithmetic, and Text"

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

== Part 1 — Hexadecimal

*Binary and hex*

a) 1. A #h(1.5em) 2. F0 #h(1.5em) 3. 9B #h(1.5em) 4. 2D
($0010#h(0.2em)1101_2$) #h(1.5em) 5. 3FF ($0011#h(0.2em)1111#h(0.2em)1111_2$)

b) 1. $0111_2$ #h(1.5em) 2. $11000100_2$ #h(1.5em) 3. $00111110_2$
#h(1.5em) 4. $11111111_2$ #h(1.5em) 5. $0001#h(0.2em)1010#h(0.2em)0000_2$

*Hex and decimal*

a) 1. 31 #h(1.5em) 2. 64 #h(1.5em) 3. 165 #h(1.5em) 4. 255 #h(1.5em)
5. 256 ($1 dot 256$)

b) 1. A #h(1.5em) 2. 1A #h(1.5em) 3. 64 #h(1.5em) 4. C8 #h(1.5em) 5. FF

*Colors:* `#2E6DA4` = 46, 109, 164. #h(1.5em) `#FF8800` = 255, 136, 0.

== Part 2 — Binary Addition

#stdtable(
  (auto, auto, auto),
  ([Task], [Result], [Check in decimal]),
  [a)], [$0111_2$], [$3 + 4 = 7$],
  [b)], [$1000_2$], [$5 + 3 = 8$],
  [c)], [$1101_2$], [$6 + 7 = 13$],
  [d)], [$00101001_2$], [$26 + 15 = 41$],
  [e)], [$10001000_2$], [$85 + 51 = 136$],
  [f)], [$10000000_2$], [$127 + 1 = 128$],
)

== Part 3 — Overflow

a)
#stdtable(
  (auto, auto, auto, auto),
  ([Task], [Real sum], [Stored (8 bits)], [Stored value]),
  [1.], [$240 + 17 = 257$], [$00000001_2$], [1],
  [2.], [$128 + 128 = 256$], [$00000000_2$], [0],
  [3.], [$180 + 100 = 280$], [$00011000_2$], [24],
)

b) $1110_2 -> 1111_2 -> 0000_2 -> 0001_2$. It shows $0001_2$.

c) The largest 8-bit number is 255. If the sum is larger than 255,
there is an overflow.

*Overflow in real life:* the counter would have wrapped around. Instead
of a very large number, it could have shown a wrong value, for example
a small or even a negative number. The video would have seemed to lose
its views.

== Part 4 — ASCII

*Encode*

`CAT` = 67 65 84 = hex 43 41 54 \
`Hi 5!` = 72 105 32 53 33 = hex 48 69 20 35 21

*Decode:* a) `Muttenz` #h(1.5em) b) `CS rocks` #h(1.5em) c) `OK`

*Letters and digits*
+ $103 - 32 = 71$. Capital letters are always 32 less than the
  matching lowercase letters.
+ The character `7` has the code 55 = $00110111_2$. The number 7 is
  $00000111_2$. They are different: one is a symbol for display, the
  other is a value for calculating.
+ As text: 4 bytes (one per character). As a number:
  $2026 = 11111101010_2$ needs 11 bits, so 2 bytes.

== Part 5 — Unicode and UTF-8

*Counting bytes:* `Basel` 5 #h(1.5em) `Zürich` 7 #h(1.5em)
`Genève` 7 #h(1.5em) `5 €` 5 #h(1.5em) `ok 👍` 7

*Broken text*
+ The *data* (the bytes) is correct: `ü` was *encoded* in UTF-8 as the
  two bytes `C3 BC`. The email program used the wrong rules for the
  *interpretation* and read each byte as a separate character:
  `C3` as `Ã` and `BC` as `¼`.
+ Most texts consist mostly of ASCII characters. Using 1 byte for them
  keeps files small, and old ASCII texts are automatically valid UTF-8.

== Part 6 — Thinking Further

+ $"E9"_(16) = 11101001_2$ → 11 bits: `00011 101001` → `11000011 10101001`
  = $"C3 A9"_(16)$.
+ `C3 B6` = `11000011 10110110`. Remove the marker bits: `00011 110110`
  = $11110110_2 = "F6"_(16)$. Code point U+00F6 is `ö`.
+ `A` = `01000001`, `a` = `01100001`. The third bit from the left is
  different. It is worth $2^5 = 32$, which is exactly the difference
  between the codes.
]
