# Lab 1 — Guess the Number (solution, core)

import random

print("I am thinking of a number between 1 and 100.")

secret = random.randint(1, 100)
guess = int(input("Your guess: "))

while guess != secret:
    if guess < secret:
        print("Too small!")
    else:
        print("Too big!")
    guess = int(input("Your guess: "))

print(f"Correct! The number was {secret}.")
