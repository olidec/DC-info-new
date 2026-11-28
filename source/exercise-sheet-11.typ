// ─────────────────────────────────────────────────────────────────────────────
// Exercise Sheet — Lesson 11: Images and Colors
//
// The answer key on the last pages is included by default so students can
// check their own work. To compile a version without it:
//   typst compile source/exercise-sheet-11.typ pdf/exercise-sheet-11-no-answers.pdf --root . --input answers=false
// ─────────────────────────────────────────────────────────────────────────────

#let course          = "Computer Science"
#let level           = "Gymnasium Muttenz"
#let term            = "2026-27"
#let lesson-num = "11"
#let sheet-type = "Exercise Sheet"
#let sheet-title = "Images and Colors"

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

// Pixel exercise: a grid plus, to its right, either the bit string of each
// row or a blank to write it in. show-fill shades the 1-pixels.
#let pixeltask(rows, size: 14pt, show-fill: false, show-bits: true) = grid(
  columns: (size,) * rows.at(0).len() + (auto,),
  align: horizon,
  ..rows.map(r => r.clusters().map(c => rect(
    width: size, height: size,
    fill: if show-fill and c == "1" { primary } else { white },
    stroke: 0.4pt + muted,
  )) + (
    pad(left: 10pt, if show-bits { raw(r) } else { blank(width: 7em) }),
  )).flatten()
)

#let swatch(c) = box(
  width: 2.4em, height: 1.2em,
  fill: c, stroke: 0.4pt + muted, radius: 1pt, baseline: 25%,
)

#let house = (
  "00011000",
  "00111100",
  "01111110",
  "11111111",
  "01000010",
  "01011010",
  "01011010",
  "01111110",
)

#let heart = (
  "01100110",
  "11111111",
  "11111111",
  "11111111",
  "01111110",
  "00111100",
  "00011000",
  "00000000",
)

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
  [You may use a calculator for the file sizes. Write down how you
   calculated each result, not just the number. The answers are at the
   end of this sheet. Only look them up once you have finished a whole
   exercise.],
)

#block(breakable: false)[
= Part 1 — Pixels and Resolution #h(1fr) #tier-core

#exercise(title: "From bits to a picture")[
  Each row of bits describes one row of pixels (1 = dark, 0 = light).
  Shade the pixels and find out what the picture shows.

  #v(0.4em)
  #align(center, pixeltask(house))
  #v(0.4em)
  The picture shows: #blank(width: 10em)
]
]

#block(breakable: false)[
#exercise(title: "From a picture to bits")[
  Write down the bits for each row of this picture.

  #v(0.4em)
  #align(center, pixeltask(heart, show-fill: true, show-bits: false))
  #v(0.4em)
  How many bytes does this picture need? #blank(width: 5em)
]
]

#exercise(title: "Resolution")[
  Calculate the number of pixels. Round to megapixels (MP).

  #v(0.4em)
  #align(center,
    writetable(
      (auto, auto, 9em, 5em),
      ([Device], [Resolution], [Pixels], [MP]),
      [HD video], [1280 × 720], [], [],
      [Full HD screen], [1920 × 1080], [], [],
      [4K screen], [3840 × 2160], [], [],
      [phone camera], [4032 × 3024], [], [],
    )
  )
]

#block(breakable: false)[
= Part 2 — Color Depth #h(1fr) #tier-core

#exercise(title: "How many colors?")[
  #text(weight: "bold")[a)] Complete the table.

  #v(0.3em)
  #align(center,
    writetable(
      (auto, 5em, 5em, 5em, 5em, 6em, 8em),
      ([Bits per pixel], [1], [2], [4], [8], [16], [24]),
      [Number of colors], [], [], [], [], [], [],
    )
  )

  #v(0.5em)
  #text(weight: "bold")[b)] An image should be able to show 1000
  different colors. How many bits per pixel are needed at least?
  #answer-space(lines: 1)

  #text(weight: "bold")[c)] In a grayscale image with 8 bits per pixel,
  which value is black and which is white? Which value is a medium gray?
  #answer-space(lines: 1)
]
]

#block(breakable: false)[
= Part 3 — File Size #h(1fr) #tier-core

#exercise(title: "Calculate the size")[
  Calculate the uncompressed size of each image in bytes. Then give it
  in a sensible unit (kB or MB, with 1 kB = 1000 bytes).

  #text(weight: "bold")[a)] 8 × 8 pixels, black and white (1 bit per pixel)
  #answer-space(lines: 1)

  #text(weight: "bold")[b)] 640 × 480 pixels, grayscale (8 bits per pixel)
  #answer-space(lines: 2)

  #text(weight: "bold")[c)] 1920 × 1080 pixels, 24-bit color
  #answer-space(lines: 2)

  #text(weight: "bold")[d)] 4032 × 3024 pixels, 24-bit color
  #answer-space(lines: 2)
]
]

#exercise(title: "Comparing sizes")[
  #text(weight: "bold")[a)] Two images have the same resolution. One is
  black and white, the other uses 24-bit color. How many times larger is
  the color image (uncompressed)?
  #answer-space(lines: 2)

  #text(weight: "bold")[b)] You double the width and the height of an
  image. What happens to the uncompressed file size? Explain.
  #answer-space(lines: 2)

  #text(weight: "bold")[c)] The photo from d) above is saved as a JPEG
  file of 3 MB. By what factor has it been compressed? What does JPEG
  do to make the file so much smaller?
  #answer-space(lines: 3)
]

#block(breakable: false)[
= Part 4 — Additive Color Mixing (RGB) #h(1fr) #tier-core

#exercise(title: "Name the color")[
  Which color do these RGB values describe?

  #v(0.4em)
  #align(center,
    writetable(
      (auto, 8em),
      ([RGB], [Color]),
      [(255, 0, 0)], [],
      [(0, 255, 0)], [],
      [(255, 255, 0)], [],
      [(0, 255, 255)], [],
      [(255, 255, 255)], [],
      [(0, 0, 0)], [],
      [(128, 128, 128)], [],
      [(255, 136, 0)], [],
    )
  )
]
]

#exercise(title: "Hex colors")[
  #text(weight: "bold")[a)] Convert to RGB values and name the color:
  `#FF00FF`, `#0000FF`, `#800000`.
  #answer-space(lines: 3)

  #text(weight: "bold")[b)] Write the hex code for (0, 128, 0) and for
  (255, 255, 255).
  #answer-space(lines: 1)

  #text(weight: "bold")[c)] Which color is lighter, `#333333` or
  `#CCCCCC`? What do both have in common?
  #answer-space(lines: 2)

  #text(weight: "bold")[d)] On a screen, all three lights of a pixel
  are switched on at full brightness. What color do you see? Why is this
  different from mixing all paints in an art class?
  #answer-space(lines: 3)
]

#block(breakable: false)[
= Part 5 — Subtractive Color Mixing (CMYK) #h(1fr) #tier-core

#exercise(title: "Mixing inks")[
  #text(weight: "bold")[a)] Complete the table.

  #v(0.3em)
  #align(center,
    writetable(
      (auto, 8em),
      ([Inks], [Result]),
      [cyan + magenta], [],
      [cyan + yellow], [],
      [magenta + yellow], [],
      [cyan + magenta + yellow], [],
      [no ink on white paper], [],
    )
  )

  #v(0.5em)
  #text(weight: "bold")[b)] Which light color does yellow ink absorb?
  #answer-space(lines: 1)

  #text(weight: "bold")[c)] Explain why a printer has a black cartridge
  (K), although it could mix black from C, M, and Y.
  #answer-space(lines: 2)
]
]

#exercise(title: "Screen or paper?")[
  Explain why screens use RGB but printers use CMYK. Use the words
  *light*, *add*, *absorb*, and *reflect*.
  #answer-space(lines: 4)
]

#block(breakable: false)[
= Part 6 — Thinking Further #h(1fr) #tier-challenge

#exercise(title: "Video and transparency")[
  #text(weight: "bold")[a)] How many bytes would one second of Full HD
  video (1920 × 1080, 24-bit color, 30 frames per second) need without
  compression? How much would a 10-minute video need?
  #answer-space(lines: 3)

  #text(weight: "bold")[b)] An RGBA image stores a fourth byte per pixel
  for transparency. How large is a 1000 × 1000 RGBA image uncompressed?
  #answer-space(lines: 1)

  #text(weight: "bold")[c)] Music on a CD is stored with 44~100 samples
  per second, 16 bits per sample, and two channels (left and right).
  How many bytes does one minute of music need?
  #answer-space(lines: 2)
]
]

// ─────────────────────────────────────────────────────────────────────────────
// ANSWER KEY
// ─────────────────────────────────────────────────────────────────────────────

#if show-answers [
#pagebreak()

= Answers

== Part 1 — Pixels and Resolution

#grid(
  columns: (1fr, 1fr),
  align: center,
  [*From bits to a picture:* a house \ #v(0.3em) #pixeltask(house, size: 11pt, show-fill: true)],
  [*From a picture to bits:* 8 bytes \ #v(0.3em) #pixeltask(heart, size: 11pt, show-fill: true)],
)

#v(0.5em)
*Resolution*

#stdtable(
  (auto, auto, auto, auto),
  ([Device], [Resolution], [Pixels], [MP]),
  [HD video], [1280 × 720], [921~600], [about 0.9],
  [Full HD screen], [1920 × 1080], [2~073~600], [about 2],
  [4K screen], [3840 × 2160], [8~294~400], [about 8],
  [phone camera], [4032 × 3024], [12~192~768], [about 12],
)

== Part 2 — Color Depth

a) 2, 4, 16, 256, 65~536, 16~777~216

b) 10 bits. $2^9 = 512$ is not enough, $2^10 = 1024$ is.

c) 0 is black, 255 is white. A medium gray is about 128 (127 or 128).

== Part 3 — File Size

*Calculate the size*
+ $8 times 8 times 1 = 64$ bits $= 8$ bytes.
+ $640 times 480 times 8 = 2#h(0.15em)457#h(0.15em)600$ bits
  $= 307#h(0.15em)200$ bytes, about 307 kB.
+ $1920 times 1080 times 3 = 6#h(0.15em)220#h(0.15em)800$ bytes,
  about 6.2 MB.
+ $4032 times 3024 times 3 = 36#h(0.15em)578#h(0.15em)304$ bytes,
  about 36.6 MB.

*Comparing sizes*
+ 24 times larger: 24 bits instead of 1 bit per pixel.
+ The size becomes 4 times as large: twice as many columns and twice as
  many rows give $2 times 2 = 4$ times as many pixels.
+ $36.6 : 3 approx 12$. JPEG is lossy: it throws away fine details and
  small color differences that the eye hardly notices.

== Part 4 — Additive Color Mixing (RGB)

*Name the color:* red, green, yellow, cyan, white, black, gray, orange.

*Hex colors*
+ `#FF00FF` = (255, 0, 255), magenta. `#0000FF` = (0, 0, 255), blue.
  `#800000` = (128, 0, 0), dark red.
+ (0, 128, 0) = `#008000` and (255, 255, 255) = `#FFFFFF`.
+ `#CCCCCC` is lighter (204 instead of 51 per channel). Both are grays,
  because red, green, and blue have the same value.
+ White. The screen *adds* light (additive mixing). Paints absorb light,
  so mixing them takes away more and more light (subtractive mixing),
  and the result gets dark.

== Part 5 — Subtractive Color Mixing (CMYK)

*Mixing inks*

a) blue, green, red, (almost) black, white

b) Blue.

c) In practice, C, M, and Y together only give a muddy dark brown.
Black ink gives a real black and sharper text, and it saves colored ink.

*Screen or paper?* A screen produces its own *light*. It starts with
black and *adds* red, green, and blue light. Paper produces no light; it
*reflects* the light that falls on it. Inks *absorb* parts of that light,
so we start with white and take colors away. Cyan, magenta, and yellow
each absorb exactly one of red, green, and blue.

== Part 6 — Thinking Further

+ $1920 times 1080 times 3 times 30 = 186#h(0.15em)624#h(0.15em)000$
  bytes per second, about 187 MB. 10 minutes are 600 seconds:
  $186#h(0.15em)624#h(0.15em)000 times 600 approx 112$ GB.
+ $1000 times 1000 times 4 = 4#h(0.15em)000#h(0.15em)000$ bytes = 4 MB.
+ $44#h(0.15em)100 times 2 times 2 times 60 = 10#h(0.15em)584#h(0.15em)000$
  bytes, about 10.6 MB. (16 bits = 2 bytes per sample, 2 channels,
  60 seconds.)
]
