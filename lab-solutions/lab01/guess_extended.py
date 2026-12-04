# Lab 1 — Guess the Number (solution with all four extensions)

import random

MAX_GUESSES = 7


def ask_number(prompt):
    """Extension 3: ask until the player types a whole number."""
    text = input(prompt)
    while not text.isdigit():
        print("Please type a whole number.")
        text = input(prompt)
    return int(text)


again = "y"
while again == "y":                                    # Extension 4
    print("I am thinking of a number between 1 and 100.")
    secret = random.randint(1, 100)
    guess = ask_number("Your guess: ")
    count = 1                                          # Extension 1

    while guess != secret and count < MAX_GUESSES:     # Extension 2
        if guess < secret:
            print("Too small!")
        else:
            print("Too big!")
        guess = ask_number("Your guess: ")
        count = count + 1

    if guess == secret:
        print(f"Correct! The number was {secret}. You needed {count} guesses.")
    else:
        print(f"You lost! The number was {secret}.")

    again = input("Play again? (y/n) ")

# Is 7 always enough? Yes, if you always guess the middle of the numbers that
# are still possible: each guess (at least) halves the remaining numbers.
# 100 -> 50 -> 25 -> 12 -> 6 -> 3 -> 1. With 7 guesses you can tell apart
# up to 2^7 - 1 = 127 numbers, so 100 numbers are always enough.
