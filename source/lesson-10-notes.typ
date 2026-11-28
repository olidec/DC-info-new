// ─────────────────────────────────────────────────────────────────────────────
// Lesson 10 — Hexadecimal, Binary Arithmetic, and Text
// Session 2 of the Computer Basics unit (before the encoding/binary/gates test)
// ─────────────────────────────────────────────────────────────────────────────

#let course          = "Computer Science"
#let level           = "Gymnasium Muttenz"
#let term            = "2026-27"
#let lesson-title    = "Hexadecimal, Binary Arithmetic, and Text"
#let lesson-subtitle = "Base 16, adding in binary, overflow, ASCII, and Unicode"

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

// Column addition: rows of digits in monospace, right-aligned, with a rule
#let addition(..rows) = {
  let r = rows.pos()
  align(center,
    table(
      columns: (auto, auto),
      stroke: none,
      inset: (x: 4pt, y: 3pt),
      align: (right, right),
      ..r.map(row => (
        text(size: 9pt, fill: muted, row.at(0)),
        if row.len() > 2 and row.at(2) == "line" {
          table.cell(stroke: (top: 0.8pt + primary), raw(row.at(1)))
        } else {
          raw(row.at(1))
        },
      )).flatten()
    )
  )
}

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
  [Convert between binary, hexadecimal, and decimal.],
  [Explain why hexadecimal is used as a short form of binary.],
  [Add binary numbers and explain what overflow is.],
  [Use an ASCII table to encode and decode text.],
  [Explain what Unicode and UTF-8 are and why they are needed.],
)

= Hexadecimal #h(1fr) #tier-core

Binary numbers get long very quickly. The number 2026 already needs
11 bits: $11111101010_2$. Long rows of 0s and 1s are hard for humans to
read and easy to copy wrongly. That is why programmers often write binary
data in the *hexadecimal* system (base 16, "hex" for short).

== Sixteen digits

Base 16 needs sixteen different digits. After 0 to 9, we use the
letters A to F:

#align(center,
  stdtable(
    (auto,) * 9,
    ([Decimal], [0], [1], [2], [3], [4], [5], [6], [7]),
    [Binary], [0000], [0001], [0010], [0011], [0100], [0101], [0110], [0111],
    [Hex], [0], [1], [2], [3], [4], [5], [6], [7],
  )
)
#v(0.3em)
#align(center,
  stdtable(
    (auto,) * 9,
    ([Decimal], [8], [9], [10], [11], [12], [13], [14], [15]),
    [Binary], [1000], [1001], [1010], [1011], [1100], [1101], [1110], [1111],
    [Hex], [8], [9], [A], [B], [C], [D], [E], [F],
  )
)

#v(0.3em)

The key fact: *one hex digit stands for exactly 4 bits.* Two hex digits
stand for exactly one byte. This makes converting between binary and hex
very easy.

== Binary to hex and back

To convert binary to hex, split the bits into groups of four, *starting
from the right*. If the leftmost group is too short, fill it with leading
zeros. Then replace each group by its hex digit.

$ 1011#h(0.3em)0110_2 = "B6"_(16) #h(3em) 10#h(0.3em)1101_2 = 0010#h(0.3em)1101_2 = "2D"_(16) $

To convert hex to binary, replace each hex digit by its four bits:

$ "C4"_(16) = 1100#h(0.3em)0100_2 $

== Hex to decimal and back

Hex is a place-value system like any other. Each position is worth 16
times as much as the position to its right: 1, 16, 256, …

$ "A5"_(16) = 10 dot 16 + 5 dot 1 = 165 $

To convert decimal to hex, divide by 16. The result is the left digit,
the remainder is the right digit (this works for numbers up to 255):

$ 200 : 16 = 12 "remainder" 8 #h(2em) => #h(2em) 200 = "C8"_(16) $

#infobox(
  "You have used hex before",
  [In your web project, you wrote colors like `#2E6DA4`. That is three
   bytes in hex: `2E`, `6D`, and `A4`. Each byte says how much red,
   green, and blue the color contains. We will look at this in detail in
   the next lesson.],
)

#check[
  + Convert to hex: #h(1em) $1111#h(0.3em)0000_2$ #h(1em) $1001#h(0.3em)1011_2$
  + Convert to binary: #h(1em) $"3E"_(16)$ #h(1em) $"FF"_(16)$
  + Convert to decimal: #h(1em) $"1F"_(16)$ #h(1em) $"40"_(16)$
]

= Adding Binary Numbers #h(1fr) #tier-core

Binary numbers are added in columns, just like decimal numbers. You
start on the right and carry over to the next column when a column is
"full". In binary, a column is already full at 2:

#align(center,
  stdtable(
    (auto, auto, auto),
    ([Sum], [Result], [Write down … carry …]),
    [$0 + 0$], [0], [0, carry 0],
    [$0 + 1$], [1], [1, carry 0],
    [$1 + 1$], [$10_2$ (= 2)], [0, carry 1],
    [$1 + 1 + 1$], [$11_2$ (= 3)], [1, carry 1],
  )
)

#v(0.3em)

*Example:* $45 + 27$ in 8-bit binary

#addition(
  ("", "00101101"),
  ("+", "00011011"),
  ("carry", "0111111 "),
  ("", "01001000", "line"),
)

Check: $01001000_2 = 64 + 8 = 72$, and $45 + 27 = 72$ #sym.checkmark

#hint[Write the carries in small digits above the next column to the
  left, so you do not forget them.]

#check[
  Add in binary and check your result in decimal:
  #h(1em) $0101_2 + 0011_2$ #h(2em) $00011010_2 + 00001111_2$
]

= Overflow #h(1fr) #tier-core

Remember that a computer stores numbers with a *fixed number of bits*.
What happens if the result of an addition does not fit?

*Example:* $200 + 100$ in 8-bit binary

#addition(
  ("", "11001000"),
  ("+", "01100100"),
  ("", "100101100", "line"),
)

The result 300 needs 9 bits. But only 8 bits are available, so the
leftmost bit is simply *lost*. What is stored is $00101100_2 = 44$.

This is called *overflow*: the result is too large for the available
bits, and the stored value "wraps around" and starts again from 0.

#infobox(
  "Analogy: a car's odometer",
  [An old mechanical odometer with six digits shows at most 999~999 km.
   Drive one more kilometer and it shows 000~000. The counter has not
   lost the car's history on purpose; it simply has no seventh digit.
   An 8-bit number behaves the same way: after 255 comes 0.],
)

== Overflow in real life

Overflow is not just a classroom problem:

- *Pac-Man (1980):* the level counter was stored in a single byte.
  When skilled players reached level 256, the counter overflowed and
  half of the screen turned into garbled symbols. The level cannot be
  completed.
- *YouTube (2014):* the view counter could store numbers up to
  $2^31 - 1 = 2#h(0.15em)147#h(0.15em)483#h(0.15em)647$. The music
  video "Gangnam Style" came close to that limit, and YouTube had to
  switch to a much larger counter.

#warnbox(
  "⚠ Overflow does not cause an error message",
  [Usually the computer just keeps calculating with the wrong value.
   That is what makes overflow bugs dangerous: the program seems to
   work, but the result is wrong.],
)

#check[
  + What does a 4-bit counter show after $1111_2$?
  + Calculate $11110000_2 + 00010001_2$ in 8 bits. What value is stored?
]

= Encoding Text: ASCII #h(1fr) #tier-core

A computer can only store numbers. To store text, every character gets
a number, and we agree on a table that says which number belongs to
which character. Such a table is called a *character set*, and turning
characters into numbers is called *encoding*.

The best-known character set is *ASCII* (American Standard Code for
Information Interchange, 1963). It uses 7 bits, so it has
$2^7 = 128$ entries:

#align(center,
  stdtable(
    (auto, auto),
    ([Codes], [Characters]),
    [0–31], [control characters, e.g. 10 = new line, 9 = tab],
    [32], [space],
    [48–57], [the digits 0 to 9],
    [65–90], [the capital letters A to Z],
    [97–122], [the lowercase letters a to z],
    [the rest], [punctuation and symbols such as `! ? @ # + -`],
  )
)

#v(0.3em)

The complete table is at the end of these notes.

*Example:* the text `Hi!`

#align(center,
  stdtable(
    (auto, auto, auto, auto),
    ([Character], [`H`], [`i`], [`!`]),
    [Decimal], [72], [105], [33],
    [Hex], [48], [69], [21],
    [Binary], [01001000], [01101001], [00100001],
  )
)

#v(0.3em)

So the three bytes `48 69 21` (in hex) are stored in the file. Only the
agreement "this is ASCII text" turns them back into `Hi!`.

#infobox(
  "Two things worth noticing",
  [*Capital and lowercase letters* are exactly 32 apart: `A` = 65,
   `a` = 97. In binary, they differ in only one bit. \
   *The digit `7` is not the number 7.* The character `7` has the code
   55. The text `2026` is stored as four bytes (one per character),
   while the number 2026 fits into two bytes.],
)

#check[
  + Encode the word `CAT` in decimal and in hex.
  + Decode the decimal codes `79 75`.
]

= Unicode and UTF-8 #h(1fr) #tier-core

ASCII was designed for English. It has no `ä`, `ö`, `ü`, or `é`, no `€`
sign, no Greek, Arabic, or Chinese characters, and certainly no emoji.
For a long time, every country used its own extended character set, and
a text written on one computer often looked broken on another.

*Unicode* solves this problem. It is one huge table for all the writing
systems of the world. Today it contains more than 150~000 characters.
Every character has a number called its *code point*, usually written
in hex with a `U+` in front:

#align(center,
  stdtable(
    (auto, auto, auto, auto),
    ([Character], [Code point], [UTF-8 bytes (hex)], [Number of bytes]),
    [`A`], [U+0041], [41], [1],
    [`ä`], [U+00E4], [C3 A4], [2],
    [`€`], [U+20AC], [E2 82 AC], [3],
    [😀], [U+1F600], [F0 9F 98 80], [4],
  )
)

#v(0.3em)

The first 128 Unicode characters are exactly the ASCII characters, with
the same numbers.

== UTF-8

Unicode says *which number* belongs to a character. *UTF-8* says *how
that number is stored* as bytes. UTF-8 uses between 1 and 4 bytes per
character:

- ASCII characters need only 1 byte, exactly as in ASCII. An English
  text in UTF-8 is just as small as in ASCII.
- Characters like `ä` or `é` need 2 bytes, `€` needs 3, emoji need 4.

UTF-8 is used by almost every website today. You have already used it:
the line `<meta charset="utf-8">` in your web project tells the browser
how to decode the bytes of your page.

#warnbox(
  "⚠ When decoding goes wrong",
  [If a program reads UTF-8 bytes with the wrong rules, you get strange
   characters. The `ü` in `Zürich` is stored as the two bytes `C3 BC`.
   A program that thinks each byte is one character shows `ZÃ¼rich`.
   The data is fine, but the interpretation is wrong. You have seen this
   idea before: data only becomes information when it is read with the
   right rules.],
)

#check[
  How many bytes does the word `Zürich` need in UTF-8? And `Basel`?
]

= How UTF-8 Marks Its Bytes #h(1fr) #tier-challenge

How does a program know whether a byte is a whole character or just
part of one? UTF-8 uses the first bits of each byte as a signal:

#align(center,
  stdtable(
    (auto, auto),
    ([Bytes], [Bit pattern (x = bits of the code point)]),
    [1], [`0xxxxxxx`],
    [2], [`110xxxxx 10xxxxxx`],
    [3], [`1110xxxx 10xxxxxx 10xxxxxx`],
    [4], [`11110xxx 10xxxxxx 10xxxxxx 10xxxxxx`],
  )
)

#v(0.3em)

*Example:* `ä` has the code point $"E4"_(16) = 11100100_2$. That is 8
bits, too many for one byte (only 7 x's). So we use 2 bytes, which have
room for $5 + 6 = 11$ bits. Fill the 8 bits up to 11 with leading zeros:
`00011 100100`. Put them into the pattern:

$ 110#h(0.2em)00011 #h(1em) 10#h(0.2em)100100 = "C3 A4"_(16) $

Try it yourself: encode `é` (code point U+00E9) in UTF-8.

= Summary

By the end of this lesson you should be able to:

#checklist(
  [Convert between binary and hex using groups of 4 bits.],
  [Convert between hex and decimal for numbers up to 255.],
  [Add two binary numbers, including carries.],
  [Explain overflow and give an example from real life.],
  [Encode and decode text with an ASCII table.],
  [Explain the difference between ASCII, Unicode, and UTF-8.],
  [Count how many bytes a short text needs in UTF-8.],
)

#pagebreak()

= ASCII Table

The printable ASCII characters (codes 32 to 126) in decimal (Dec), hex
(Hex), and as characters (Chr).

#v(0.3em)

#align(center,
  text(size: 9pt,
    table(
      columns: (auto,) * 9,
      stroke: none,
      inset: (x: 6pt, y: 2.5pt),
      align: center,
      fill: (col, row) => if row == 0 { primary } else if calc.rem(col, 3) == 2 { light } else { white },
      table.header(
        ..(([Dec], [Hex], [Chr]) * 3).map(h => text(weight: "bold", fill: white, h))
      ),
  [32], [20], [_space_], [64], [40], raw("@"), [96], [60], raw("`"),
  [33], [21], raw("!"), [65], [41], raw("A"), [97], [61], raw("a"),
  [34], [22], raw("\""), [66], [42], raw("B"), [98], [62], raw("b"),
  [35], [23], raw("#"), [67], [43], raw("C"), [99], [63], raw("c"),
  [36], [24], raw("$"), [68], [44], raw("D"), [100], [64], raw("d"),
  [37], [25], raw("%"), [69], [45], raw("E"), [101], [65], raw("e"),
  [38], [26], raw("&"), [70], [46], raw("F"), [102], [66], raw("f"),
  [39], [27], raw("'"), [71], [47], raw("G"), [103], [67], raw("g"),
  [40], [28], raw("("), [72], [48], raw("H"), [104], [68], raw("h"),
  [41], [29], raw(")"), [73], [49], raw("I"), [105], [69], raw("i"),
  [42], [2A], raw("*"), [74], [4A], raw("J"), [106], [6A], raw("j"),
  [43], [2B], raw("+"), [75], [4B], raw("K"), [107], [6B], raw("k"),
  [44], [2C], raw(","), [76], [4C], raw("L"), [108], [6C], raw("l"),
  [45], [2D], raw("-"), [77], [4D], raw("M"), [109], [6D], raw("m"),
  [46], [2E], raw("."), [78], [4E], raw("N"), [110], [6E], raw("n"),
  [47], [2F], raw("/"), [79], [4F], raw("O"), [111], [6F], raw("o"),
  [48], [30], raw("0"), [80], [50], raw("P"), [112], [70], raw("p"),
  [49], [31], raw("1"), [81], [51], raw("Q"), [113], [71], raw("q"),
  [50], [32], raw("2"), [82], [52], raw("R"), [114], [72], raw("r"),
  [51], [33], raw("3"), [83], [53], raw("S"), [115], [73], raw("s"),
  [52], [34], raw("4"), [84], [54], raw("T"), [116], [74], raw("t"),
  [53], [35], raw("5"), [85], [55], raw("U"), [117], [75], raw("u"),
  [54], [36], raw("6"), [86], [56], raw("V"), [118], [76], raw("v"),
  [55], [37], raw("7"), [87], [57], raw("W"), [119], [77], raw("w"),
  [56], [38], raw("8"), [88], [58], raw("X"), [120], [78], raw("x"),
  [57], [39], raw("9"), [89], [59], raw("Y"), [121], [79], raw("y"),
  [58], [3A], raw(":"), [90], [5A], raw("Z"), [122], [7A], raw("z"),
  [59], [3B], raw(";"), [91], [5B], raw("["), [123], [7B], raw("{"),
  [60], [3C], raw("<"), [92], [5C], raw("\\"), [124], [7C], raw("|"),
  [61], [3D], raw("="), [93], [5D], raw("]"), [125], [7D], raw("}"),
  [62], [3E], raw(">"), [94], [5E], raw("^"), [126], [7E], raw("~"),
  [63], [3F], raw("?"), [95], [5F], raw("_"), [], [], [],
    )
  )
)

#pagebreak()

= Check Your Answers

*Check yourself 1*
+ $"F0"_(16)$ and $"9B"_(16)$
+ $"3E"_(16) = 0011#h(0.3em)1110_2$ and $"FF"_(16) = 1111#h(0.3em)1111_2$
+ $"1F"_(16) = 16 + 15 = 31$ and $"40"_(16) = 4 dot 16 = 64$

*Check yourself 2*
- $0101_2 + 0011_2 = 1000_2$ ($5 + 3 = 8$)
- $00011010_2 + 00001111_2 = 00101001_2$ ($26 + 15 = 41$)

*Check yourself 3*
+ $0000_2$. The counter wraps around to 0.
+ $240 + 17 = 257$ does not fit into 8 bits. The 9th bit is lost, and
  $00000001_2 = 1$ is stored.

*Check yourself 4*
+ `C A T` = 67 65 84 (decimal) = 43 41 54 (hex)
+ 79 = `O`, 75 = `K`: the text is `OK`.

*Check yourself 5*

`Zürich` needs 7 bytes: 5 ASCII letters with 1 byte each, plus 2 bytes
for `ü`. `Basel` needs 5 bytes.

*Challenge*

$"E9"_(16) = 11101001_2$, filled up to 11 bits: `00011 101001`. In the
pattern: `11000011 10101001` = $"C3 A9"_(16)$.
