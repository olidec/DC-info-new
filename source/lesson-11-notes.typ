// ─────────────────────────────────────────────────────────────────────────────
// Lesson 11 — Images and Colors
// Session 3 of the Computer Basics unit (before the encoding/binary/gates test)
// ─────────────────────────────────────────────────────────────────────────────

#let course          = "Computer Science"
#let level           = "Gymnasium Muttenz"
#let term            = "2026-27"
#let lesson-title    = "Images and Colors"
#let lesson-subtitle = "Pixels, color depth, file size, and mixing colors"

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

// Pixel grid: one string of 0s and 1s per row; 1 = dark pixel
#let pixelgrid(rows, size: 11pt) = grid(
  columns: (size,) * rows.at(0).len(),
  ..rows.map(r => r.clusters().map(c => rect(
    width: size, height: size,
    fill: if c == "1" { primary } else { white },
    stroke: 0.4pt + muted,
  ))).flatten()
)

// Color swatch for inline use
#let swatch(c) = box(
  width: 2.4em, height: 1.2em,
  fill: c, stroke: 0.4pt + muted, radius: 1pt, baseline: 25%,
)

#let smiley = (
  "00111100",
  "01000010",
  "10100101",
  "10000001",
  "10100101",
  "10011001",
  "01000010",
  "00111100",
)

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
  [Explain what pixels and resolution are.],
  [Explain how many colors a given color depth allows.],
  [Calculate the uncompressed file size of an image.],
  [Explain additive (RGB) and subtractive (CMYK) color mixing.],
  [Read RGB values from a CSS hex color code.],
)

= Pixels and Resolution #h(1fr) #tier-core

Zoom far enough into any picture on a screen and you will see small
squares. A digital image is a *grid of tiny squares* called *pixels*
(short for "picture elements"). Each pixel has exactly one color, and
the computer stores that color as a number.

The simplest case is a black-and-white image. Each pixel is either
dark (1) or light (0), so it needs exactly *one bit*:

#align(center,
  grid(
    columns: (auto, auto),
    column-gutter: 3em,
    align: horizon,
    pixelgrid(smiley, size: 14pt),
    block(
      fill: rgb("#F0F0F0"), inset: 10pt, radius: 2pt,
      text(size: 10pt, raw(smiley.join("\n"))),
    ),
  )
)

#v(0.3em)

This image has 8 rows of 8 pixels, so it is stored as $8 dot 8 = 64$
bits = 8 bytes. Without the rule "8 pixels per row, 1 = dark", the
64 bits would mean nothing at all. Again: data needs a rule to become
information.

The *resolution* of an image is its width × height in pixels:

#align(center,
  stdtable(
    (auto, auto, auto),
    ([Example], [Resolution], [Pixels]),
    [HD video], [1280 × 720], [921~600],
    [Full HD screen], [1920 × 1080], [2~073~600 (about 2 million)],
    [4K screen], [3840 × 2160], [8~294~400],
    [phone camera], [4032 × 3024], [12~192~768 (about 12 million)],
  )
)

#v(0.3em)

One million pixels are called a *megapixel* (MP). A "12 MP camera"
takes pictures with about 12 million pixels.

#check[
  + A picture has a resolution of 800 × 600. How many pixels does it have?
  + Is that more or less than 1 megapixel?
]

= Color Depth #h(1fr) #tier-core

With one bit per pixel, there are only two colors. To store more
colors, we need more bits per pixel. The number of bits per pixel is
called the *color depth*.

#align(center,
  stdtable(
    (auto, auto, auto),
    ([Color depth], [Number of colors], [Typical use]),
    [1 bit], [$2^1 = 2$], [black and white],
    [8 bits], [$2^8 = 256$], [grayscale: 0 = black, 255 = white],
    [24 bits], [$2^24 = 16#h(0.15em)777#h(0.15em)216$], [color photos ("true color")],
  )
)

#v(0.3em)

24 bits are made of three bytes: one each for *red*, *green*, and
*blue* (RGB). Each byte can be 0 to 255. More than 16 million colors
are more than the human eye can tell apart, which is why 24 bits are
enough for almost everything.

#check[
  + How many different colors can an image with 4 bits per pixel have?
  + How many bits per pixel do you need for at least 100 shades of gray?
]

= File Size #h(1fr) #tier-core

If every pixel is stored separately, the size of an image is easy to
calculate:

$ "size in bits" = "width" times "height" times "bits per pixel" $

Divide by 8 to get the size in bytes.

#pagebreak()

*Example:* a Full HD image (1920 × 1080) with 24-bit color

#steps(
  [Pixels: $1920 times 1080 = 2#h(0.15em)073#h(0.15em)600$],
  [Bits: $2#h(0.15em)073#h(0.15em)600 times 24 = 49#h(0.15em)766#h(0.15em)400$],
  [Bytes: $49#h(0.15em)766#h(0.15em)400 : 8 = 6#h(0.15em)220#h(0.15em)800$, so about 6.2 MB],
)

#hint[A shortcut for 24-bit images: 24 bits are 3 bytes, so you can
  calculate width × height × 3 to get the size in bytes directly.]

#infobox(
  "Why are real image files smaller?",
  [A photo from your phone is usually only 2 to 4 MB, although it has
   12 million pixels. Image files are *compressed*. *PNG* stores the
   image more cleverly but keeps every pixel exactly (lossless). *JPEG*
   throws away details that the eye hardly notices (lossy), which makes
   files much smaller. Our formula gives the size *before* compression.],
)

#check[
  + What is the uncompressed size of an image of 100 × 100 pixels with
    24-bit color, in bytes and in kB?
  + An image is twice as wide and twice as high as another one with the
    same color depth. How much larger is its file?
]

= Additive Color Mixing: RGB #h(1fr) #tier-core

A screen *gives off light*. If you look at a screen through a magnifying
glass, you see that every pixel consists of three tiny lights: one red,
one green, and one blue. By changing how bright each of them is, the
screen can show any color.

This is called *additive* mixing: we start with black (no light) and
*add* light.

#align(center,
  table(
    columns: (auto, auto, auto, auto, auto),
    stroke: none,
    inset: 6pt,
    align: horizon + center,
    [red], [+], [green], [=], [yellow],
    swatch(rgb(255, 0, 0)), [], swatch(rgb(0, 255, 0)), [], swatch(rgb(255, 255, 0)),
    [red], [+], [blue], [=], [magenta],
    swatch(rgb(255, 0, 0)), [], swatch(rgb(0, 0, 255)), [], swatch(rgb(255, 0, 255)),
    [green], [+], [blue], [=], [cyan],
    swatch(rgb(0, 255, 0)), [], swatch(rgb(0, 0, 255)), [], swatch(rgb(0, 255, 255)),
    [all three], [], [], [=], [white],
    [], [], [], [], swatch(rgb(255, 255, 255)),
  )
)

== RGB values

Each of the three lights gets a value from 0 (off) to 255 (full
brightness). A color is written as three numbers (R, G, B):

#align(center,
  stdtable(
    (auto, auto, auto, auto),
    ([Color], [], [RGB], [CSS hex]),
    [black], swatch(rgb(0, 0, 0)), [(0, 0, 0)], [`#000000`],
    [white], swatch(rgb(255, 255, 255)), [(255, 255, 255)], [`#FFFFFF`],
    [red], swatch(rgb(255, 0, 0)), [(255, 0, 0)], [`#FF0000`],
    [yellow], swatch(rgb(255, 255, 0)), [(255, 255, 0)], [`#FFFF00`],
    [gray], swatch(rgb(128, 128, 128)), [(128, 128, 128)], [`#808080`],
    [steel blue], swatch(rgb(46, 109, 164)), [(46, 109, 164)], [`#2E6DA4`],
  )
)

#v(0.3em)

Now you can read the color codes from your web project: `#2E6DA4`
means red = $"2E"_(16) = 46$, green = $"6D"_(16) = 109$, and
blue = $"A4"_(16) = 164$. There is more blue than anything else, so the
color is a blue.

#infobox(
  "Grays",
  [Whenever red, green, and blue have the *same* value, the result is a
   gray. The higher the value, the lighter the gray: `#333333` is dark
   gray, `#CCCCCC` is light gray.],
)

#check[
  + Which color is (255, 0, 255)? Which color is `#FFFF00`?
  + Write the hex code for white and for black.
]

= Subtractive Color Mixing: CMYK #h(1fr) #tier-core

Paper does not give off light. It *reflects* the light that falls on
it. White paper reflects all colors. Ink works like a filter: it
*absorbs* (takes away) some colors and reflects the rest. This is why
mixing inks is called *subtractive*: we start with white and *take
away* light.

Printers use three basic inks: *cyan*, *magenta*, and *yellow* (CMY).
Each one absorbs exactly one of the three light colors:

#pagebreak()
#align(center,
  stdtable(
    (auto, auto, auto, auto),
    ([Ink], [], [Absorbs], [Reflects]),
    [cyan], swatch(rgb(0, 255, 255)), [red], [green and blue],
    [magenta], swatch(rgb(255, 0, 255)), [green], [red and blue],
    [yellow], swatch(rgb(255, 255, 0)), [blue], [red and green],
  )
)

#v(0.3em)

When you mix two inks, both absorb their color, and only one color is
left:

#align(center,
  table(
    columns: (auto, auto, auto, auto, auto),
    stroke: none,
    inset: 6pt,
    align: horizon + center,
    [cyan], [+], [magenta], [=], [blue],
    swatch(rgb(0, 255, 255)), [], swatch(rgb(255, 0, 255)), [], swatch(rgb(0, 0, 255)),
    [cyan], [+], [yellow], [=], [green],
    swatch(rgb(0, 255, 255)), [], swatch(rgb(255, 255, 0)), [], swatch(rgb(0, 255, 0)),
    [magenta], [+], [yellow], [=], [red],
    swatch(rgb(255, 0, 255)), [], swatch(rgb(255, 255, 0)), [], swatch(rgb(255, 0, 0)),
  )
)

#v(0.3em)

In theory, all three inks together absorb all light and give black. In
practice, the result is a muddy dark brown. That is why printers have a
fourth ink: black, called *K* (for "key"). Black ink also makes text
sharper and is cheaper than using three colored inks at once. Together
this gives *CMYK*.

#infobox(
  "RGB and CMY are opposites",
  [The basic colors of one system are the mixed colors of the other.
   Red + green light give yellow; yellow ink absorbs blue. Each ink is
   exactly "white light minus one RGB color".],
)

#warnbox(
  "⚠ Screen or paper?",
  [*Screens* start dark and add light: RGB. *Printers* start with white
   paper and take light away: CMYK. Colors on screen are always shown
   in RGB, even if you are designing something to print. That is why a
   printed poster can look a little different from the file on your
   screen.],
)

#check[
  + What color do you get when you mix cyan and yellow ink?
  + Which two inks does a printer use to print red?
  + Why does a printer need black ink, if cyan, magenta, and yellow
    together should already give black?
]

= Sound and Video: The Same Idea #h(1fr) #tier-extension

_This section is not part of the test, but it shows how far the idea
of pixels goes._

*Sound* is a wave: the air pressure changes continuously. To store it,
a microphone measures the wave many times per second. This is called
*sampling*. Each measurement is rounded to a whole number and stored in
binary. Music on a CD uses 44~100 measurements per second, each with
16 bits. A sample is like a pixel, but in time instead of space.

*Video* is a sequence of still images (called *frames*) shown very
quickly one after the other, for example 30 frames per second. Your
brain sees movement.

= How Big Would a Video Be? #h(1fr) #tier-challenge

+ Calculate how many bytes one second of Full HD video (1920 × 1080,
  24-bit color, 30 frames per second) would need without compression.
+ A 10-second Full HD video from a phone is typically around 20 MB.
  By what factor has it been compressed?
+ Many images also have a fourth channel called *alpha*, which stores
  how transparent a pixel is. How many bits per pixel does an RGBA image
  with 8 bits per channel need? How does that change the file size?

= Summary

By the end of this lesson you should be able to:

#checklist(
  [Explain what a pixel and the resolution of an image are.],
  [Calculate the number of colors for a given color depth.],
  [Calculate the uncompressed size of an image in bits and bytes.],
  [Explain additive mixing (RGB) and name the mixed colors.],
  [Explain subtractive mixing (CMYK) and why printers need black ink.],
  [Explain why screens use RGB and printers use CMYK.],
  [Convert a CSS hex color into its RGB values.],
)

#pagebreak()

= Check Your Answers

*Check yourself 1*
+ $800 times 600 = 480#h(0.15em)000$ pixels.
+ Less than 1 megapixel (1 million pixels).

*Check yourself 2*
+ $2^4 = 16$ colors.
+ 7 bits: $2^6 = 64$ is not enough, $2^7 = 128$ is.

*Check yourself 3*
+ $100 times 100 times 24 = 240#h(0.15em)000$ bits $= 30#h(0.15em)000$
  bytes $= 30$ kB.
+ 4 times as large: it has twice as many columns *and* twice as many
  rows, so $2 times 2 = 4$ times as many pixels.

*Check yourself 4*
+ (255, 0, 255) is magenta. `#FFFF00` = (255, 255, 0) is yellow.
+ White: `#FFFFFF`. Black: `#000000`.

*Check yourself 5*
+ Green. Cyan absorbs red, yellow absorbs blue; only green is reflected.
+ Magenta and yellow.
+ In practice, the three inks only give a muddy dark brown. Black ink
  gives a real black, sharper text, and saves colored ink.

*Challenge*
+ $1920 times 1080 times 3 times 30 = 186#h(0.15em)624#h(0.15em)000$
  bytes, about 187 MB per second.
+ 10 seconds would need about 1~866 MB. $1866 : 20 approx 93$, so the
  video has been compressed by a factor of about 90.
+ $4 times 8 = 32$ bits per pixel. The uncompressed file becomes
  $32 / 24 = 4/3$ times as large, that is one third larger.
