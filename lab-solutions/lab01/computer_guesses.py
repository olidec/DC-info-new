# Lab 1 — Challenge: the computer guesses (solution)

# Parts 1 and 2: interactive version
print("Think of a number between 1 and 100. I will guess it.")

low = 1
high = 100
count = 0
answer = ""

while answer != "c":
    guess = (low + high) // 2           # always the middle
    count = count + 1
    answer = input(f"Is it {guess}? (s = too small, b = too big, c = correct) ")
    if answer == "s":
        low = guess + 1
    elif answer == "b":
        high = guess - 1

print(f"I found it with {count} guesses.")

# Why 7 guesses are always enough: every answer halves the range of numbers
# that are still possible. After k guesses, at most 100 / 2^k numbers are
# left. Since 2^7 = 128 > 100, after 7 guesses only one number can be left.
# It is the same idea as binary numbers: 7 yes/no answers = 7 bits, and
# 7 bits can tell apart 128 different values.


# Part 3: try all secret numbers automatically
def guesses_needed(secret):
    low, high, count = 1, 100, 0
    while True:
        guess = (low + high) // 2
        count = count + 1
        if guess == secret:
            return count
        if guess < secret:
            low = guess + 1
        else:
            high = guess - 1


worst = 0
for secret in range(1, 101):
    worst = max(worst, guesses_needed(secret))
print(f"Over all 100 numbers, the computer never needed more than {worst} guesses.")
