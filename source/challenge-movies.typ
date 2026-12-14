// ─────────────────────────────────────────────────────────────────────────────
// Thinking Problem — The Library of All Movies
//
// The answer key on the last pages is included by default so students can
// check their own work. To compile a version without it:
//   typst compile source/challenge-movies.typ pdf/challenge-movies-no-answers.pdf --root . --input answers=false
// ─────────────────────────────────────────────────────────────────────────────

#let course          = "Computer Science"
#let level           = "Gymnasium Muttenz"
#let term            = "2026-27"
#let lesson-num = "9"
#let sheet-type = "Thinking Problem"
#let sheet-title = "The Library of All Movies"

#let show-answers = sys.inputs.at("answers", default: "true") != "false"

// ── Page setup ────────────────────────────────────────────────────────────────
#set page(
  paper: "a4",
  margin: (top: 2.8cm, bottom: 2.5cm, left: 2.5cm, right: 2.5cm),
  header: context {
    set text(size: 9pt, fill: rgb("#999999"))
    grid(
      columns: (1fr, 1fr),
      align(left,  [#sheet-type]),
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
  text(size: 11pt, fill: muted)[A thinking problem about counting, numbers, and meaning]
  v(0.3em)
  line(length: 100%, stroke: 1pt + accent)
  v(0.8em)
}

#note(
  "About this problem",
  [This problem is for those who like to think hard. There is no single
   correct answer to copy down: the goal is to find out *why* something
   that sounds impossible is not. Work with a partner if you like. You may
   use a calculator. Hints are on the last page, but try for a while
   before you look.],
)

= The Paradox #h(1fr) #tier-challenge

We look at all possible *HD movies* with these properties:

- resolution 1280 × 720 pixels, 24-bit color,
- 30 frames per second,
- exactly 90 minutes long, without sound.

A movie is nothing but a long sequence of bits. There are only finitely
many different sequences of a given length, so there are only *finitely
many* possible movies. That number is huge, but it is a definite number.
Let us call it $M$.

Now imagine the following list of movies:

- *Movie 1* shows the number 1 on the screen for 90 minutes.
- *Movie 2* shows the number 2 on the screen for 90 minutes.
- *Movie 3* shows the number 3, and so on.

Each movie in the list shows its own number. For large numbers, the
movie may use any trick it likes to show the number: many digits per
frame, digits spread over many frames, powers, formulas, or any other
notation.

We continue this list until it contains $M$ movies, exactly as many as
there are possible movies at all.

#infobox(
  "The paradox",
  [The list contains $M$ different movies, and there are only $M$ possible
   movies. So the list must contain *every* possible movie. But every
   movie in the list just shows a number. Where are all the real films,
   the cartoons, the documentaries? Are they all secretly "number
   movies"?],
)

Your task is to find out what is going on. The following questions lead
you there step by step.

#pagebreak()
= Step 1 — How Many Movies Are There? #h(1fr) #tier-challenge

#exercise(title: "Counting bits")[
  #text(weight: "bold")[a)] How many frames does one movie have?
  #answer-space(lines: 1)

  #text(weight: "bold")[b)] How many bits does one frame need? How many
  bits does the whole movie need? Call this number $N$. How many gigabytes
  is that?
  #answer-space(lines: 2)

  #text(weight: "bold")[c)] Explain why the number of possible movies is
  $M = 2^N$.
  #answer-space(lines: 2)

  #text(weight: "bold")[d)] Your calculator cannot show $2^N$. But you can
  find out how many *digits* it has: a number $2^N$ has about
  $N dot 0.30103$ digits in decimal. How many digits does $M$ have? If you
  printed $M$ with 5000 digits per page, how many pages would you need?
  #answer-space(lines: 2)
]

#pagebreak()
= Step 2 — Writing Numbers on the Screen #h(1fr) #tier-challenge

#exercise(title: "Plain digits")[
  Suppose each digit is drawn in a block of 8 × 12 pixels, so that it is
  still readable.

  #text(weight: "bold")[a)] How many digits fit on one frame? How many
  digits can a whole movie show if every frame is filled with digits?
  #answer-space(lines: 2)

  #text(weight: "bold")[b)] Compare your answer with Step 1d. Up to which
  movie number can the list work with plain digits? What fraction of the
  list is that, roughly?
  #answer-space(lines: 3)
]

#exercise(title: "Clever notations")[
  For most of the list, plain digits are not enough. So the movies must
  use cleverer notations, like $10^(1000)$ or $2^(2^(100))$.

  #text(weight: "bold")[a)] Clever notations can show some gigantic
  numbers in a few frames. Can they show *every* number from 1 to $M$?
  Think about how many different movies there are, and how many different
  numbers you want to show. What does this tell you about any notation
  whatsoever?
  #answer-space(lines: 4)

  #text(weight: "bold")[b)] Suppose someone has found a notation that
  really works for all numbers from 1 to $M$, so that every movie in the
  list shows a different number. How much "freedom" is left in the movies?
  Could two different numbers share the same movie?
  #answer-space(lines: 3)
]

= Step 3 — The Twist #h(1fr) #tier-challenge

#exercise(title: "Your favorite film")[
  Take your favorite film (cut to 90 minutes, without sound). Like every
  movie, it is a sequence of $N$ bits.

  #text(weight: "bold")[a)] Read these $N$ bits as one gigantic binary
  number $k$. Which notation turns the number $k$ into exactly your
  favorite film?
  #answer-space(lines: 3)

  #text(weight: "bold")[b)] So is your favorite film a "number movie" or
  a "real film"? Use the words *data*, *information*, and
  *interpretation* (from Lesson 9) in your answer.
  #answer-space(lines: 4)

  #text(weight: "bold")[c)] Now explain the paradox in your own words.
  Where exactly does the argument at the beginning go wrong, or does it
  not go wrong at all?
  #answer-space(lines: 5)
]

#pagebreak()
= Thinking Further #h(1fr) #tier-challenge

#exercise(title: "Numbers nobody can describe")[
  #text(weight: "bold")[a)] A short text of at most 280 characters, using
  about 100 different symbols, can describe a number, for example "the
  number of atoms in the Milky Way" or "$2^(2^(2^(10)))$". How many
  different texts of this kind are there, roughly? Compare this with $M$.
  What follows for most of the numbers from 1 to $M$?
  #answer-space(lines: 4)

  #text(weight: "bold")[b)] Look at this description: _"the smallest
  number that cannot be described in fewer than twenty words."_ Count its
  words. What is strange about it?
  #answer-space(lines: 3)
]

#infobox(
  "If you want to read more",
  [The writer Jorge Luis Borges described a similar idea in his short
   story _The Library of Babel_: a library that contains every possible
   book of a certain length. The puzzle in Part b) is known as *Berry's
   paradox*.],
)

#pagebreak()

= Hints

Try these one at a time, only when you are stuck.

- *Step 1:* 90 minutes are $90 dot 60$ seconds. One pixel with 24-bit
  color needs 24 bits.
- *Step 2, clever notations:* every notation produces a movie. How many
  different movies are there? How many numbers do you need to show?
- *Step 3:* the rule "read the pixels as one big binary number" is also a
  notation. A strange one, but a perfectly good one.

// ─────────────────────────────────────────────────────────────────────────────
// ANSWER KEY
// ─────────────────────────────────────────────────────────────────────────────

#if show-answers [
#pagebreak()

= Answers

== Step 1

+ $90 dot 60 dot 30 = 162#h(0.15em)000$ frames.
+ One frame: $1280 dot 720 dot 24 = 22#h(0.15em)118#h(0.15em)400$ bits.
  The movie: $N = 162#h(0.15em)000 dot 22#h(0.15em)118#h(0.15em)400
  = 3#h(0.15em)583#h(0.15em)180#h(0.15em)800#h(0.15em)000$ bits, about
  3.6 trillion bits or 448 GB.
+ Each of the $N$ bits can be 0 or 1, independently of the others. That
  gives $2 dot 2 dot … dot 2 = 2^N$ different bit sequences, and each one
  is a different movie.
+ $M = 2^N$ has about $N dot 0.30103 approx 1.08 dot 10^(12)$ digits:
  more than a trillion digits. Printed with 5000 digits per page, that is
  about 216 million pages, just to write down how many movies there are.

== Step 2

*Plain digits*
+ $160 dot 60 = 9600$ digits per frame,
  $9600 dot 162#h(0.15em)000 approx 1.56 dot 10^9$ digits per movie.
+ With plain digits, the list only works up to a number with about
  $1.56 dot 10^9$ digits. But $M$ has about $1.08 dot 10^(12)$ digits,
  roughly 700 times as many *digits*. As a fraction of the list, that is
  about $10^(1.56 dot 10^9) : 10^(1.08 dot 10^(12))$: so close to 0 that
  it does not matter. Practically *all* movies in the list need a cleverer
  notation.

*Clever notations*
+ No notation can show more than $M$ different numbers, because there are
  only $M$ different movies (this is the *pigeonhole principle*). To show
  all $M$ numbers, a notation must use every single possible movie, and
  each one for a different number.
+ No freedom is left at all: every possible movie is used, and each one
  stands for exactly one number. Two numbers can never share a movie. So
  the "notation" is nothing but a rule that gives every possible movie a
  number, a numbering of all movies.

== Step 3

+ The notation "read all pixels, frame by frame, as one binary number"
  turns $k$ into exactly your favorite film. Under this rule, your
  favorite film *is* movie number $k$ in the list.
+ Both. The film is *data*: a sequence of $N$ bits. Whether we see a
  film or a number is a question of *interpretation*: with the rules "show
  these bits as pixels", it is a film; with the rule "read these bits as
  a binary number", it is the number $k$. The *information* we get depends
  on the rules, not on the bits. This is exactly the idea from Lesson 9:
  the byte `01000001` is both 65 and the letter A.
+ The argument does not go wrong: the list really contains every possible
  movie, including all real films. What is misleading is the phrase "a
  screen showing a number". For small numbers it suggests digits on a
  screen. For almost all numbers in the list, "showing the number" means
  using all $N$ bits of the movie, and then any movie can be read as a
  number. Being a "number movie" is not a property of the movie, but of
  the way we look at it.

== Thinking Further

+ Roughly $100^(280) = 10^(560)$ texts. That is a number with 561 digits,
  while $M$ has more than a trillion digits. So short texts can describe
  only a tiny fraction of the numbers from 1 to $M$. Almost all of these
  numbers have *no* short description: the shortest way to describe them
  is to write down all their digits. A movie showing such a number is
  indistinguishable from "random noise", or from any other movie.
+ The description has only 12 words. If such a number existed, we would
  have just described it in fewer than twenty words, which contradicts its
  definition. The way out: "can be described" is not a precise enough
  rule. Computer science needs exact rules for what counts as a
  description, which leads to the idea of *Kolmogorov complexity*.
]
