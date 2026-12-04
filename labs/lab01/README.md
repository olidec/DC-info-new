# Lab 1 — Guess the Number

Today you write your first real Python program: a game in which the computer
thinks of a number and you have to guess it. On the way, you learn how
Python handles variables, input, decisions, and loops.

You already know most of these ideas from JavaScript. Python just writes them
a little differently.

**By the end of this lab you can:**

- read input from the keyboard and convert it into a number,
- make decisions with `if`, `elif`, and `else`,
- repeat code with a `while` loop,
- use the `random` module.

Remember: **Sync Changes** first, then commit and push after every part.

---

## From JavaScript to Python

| What | JavaScript | Python |
|---|---|---|
| Output | `console.log("Hi")` | `print("Hi")` |
| Variable | `let x = 5;` | `x = 5` |
| Input | `prompt("Name?")` | `input("Name? ")` |
| Comparison | `x === 5` | `x == 5` |
| Blocks | `{ … }` | a colon `:` and **indentation** |
| Else if | `else if` | `elif` |
| And / or / not | `&&` / `\|\|` / `!` | `and` / `or` / `not` |
| Comment | `// …` | `# …` |

The biggest difference: **Python uses indentation instead of curly braces.**
Everything that is indented (4 spaces) after a line ending in `:` belongs to
that block:

```python
if x > 10:
    print("big")       # inside the if
    print("really")    # inside the if
print("done")          # after the if
```

If the indentation is wrong, Python stops with an `IndentationError`.

---

## ★ Part 1 — Warm-up

Open `warmup.py`. It contains four small tasks. Solve them one after the
other, run the file after each task, and commit when all four work.

### Watch out: input is always text

`input()` always returns a **string** (text), even if you type a number:

```python
age = input("How old are you? ")   # you type 15
print(age + 1)                     # error: cannot add text and a number
```

Convert the text into a whole number with `int()`:

```python
age = int(input("How old are you? "))
print(age + 1)                     # 16
```

### Putting values into text: f-strings

Write an `f` in front of the quotes, and Python replaces everything in curly
braces with its value:

```python
name = "Anna"
age = 15
print(f"{name} is {age} years old.")    # Anna is 15 years old.
```

---

## ★ Part 2 — The guessing game

Open `guess.py`. The computer picks a secret number from 1 to 100. The player
guesses until they get it right. After each guess, the program says whether
the guess was too small or too big.

A game could look like this:

```
I am thinking of a number between 1 and 100.
Your guess: 50
Too big!
Your guess: 25
Too small!
Your guess: 37
Correct! The number was 37.
```

### What you need

**Random numbers:** `random.randint(1, 100)` gives a random whole number from
1 to 100 (both included). You need `import random` at the top of the file.

**The while loop** repeats its block as long as its condition is true:

```python
count = 1
while count <= 3:
    print(count)
    count = count + 1
print("done")
```

This prints 1, 2, 3, and then `done`.

### Steps

The file contains comments marked `TODO`. Replace them with code, one by one:

1. Pick the secret number.
2. Ask for a first guess.
3. Repeat as long as the guess is not the secret number: say whether it was
   too small or too big, and ask for the next guess.
4. After the loop, congratulate the player.

> **Tip:** While you test, print the secret number at the start, so you know
> the right answer. Remove that line when everything works.

Commit and push when the game works.

---

## ◆ Extension 1 — Count the guesses

At the end, the program says how many guesses the player needed:

```
Correct! The number was 37. You needed 3 guesses.
```

Use a variable that starts at 1 and goes up by 1 with every new guess.

## ◆ Extension 2 — Limited guesses

The player only has **7 guesses**. If they have not found the number after
7 guesses, the game ends with `You lost! The number was 37.`

Think about it: is 7 guesses always enough if the player plays cleverly?
Write your answer as a comment at the end of `guess.py`.

*Hint:* how many numbers are left after each clever guess? Lesson 9 might
help.

## ◆ Extension 3 — Wrong input

What happens if the player types `hello` instead of a number? Try it.
Change your program so that it says `Please type a whole number.` and asks
again instead of crashing.

*Hint:* `text.isdigit()` is `True` if a string consists only of digits.

## ◆ Extension 4 — Play again

After a game, the program asks `Play again? (y/n)` and starts a new game if
the player types `y`.

*Hint:* put the whole game inside another `while` loop.

---

## ▲ Challenge — The computer guesses

Swap roles: **you** think of a number from 1 to 100, and the computer guesses.
After each guess, you answer `s` (too small), `b` (too big), or `c` (correct).
Write the program in `computer_guesses.py`.

1. Find a strategy so that the computer **never** needs more than 7 guesses.
   *Hint:* the computer should always know the smallest and the largest
   number that is still possible.
2. Explain in a comment why 7 guesses are always enough. What does this have
   to do with $2^7 = 128$?
3. Write a second version that plays all 100 possible secret numbers by
   itself (without any input) and prints the largest number of guesses it
   ever needed.

This strategy has a name: **binary search**. It will come back later this
semester.

---

## Be ready to explain

In the oral at the end of the semester, you may be asked questions like these
about your code:

- Why do you need `int()` around `input()`?
- What would happen if you forgot to ask for a new guess inside the loop?
- Point to the line where the program decides between "too small" and
  "too big". What happens if both conditions are false?
