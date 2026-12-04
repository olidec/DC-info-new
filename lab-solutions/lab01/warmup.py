# Lab 1 — Warm-up (solution)

# Task 1
name = input("What is your name? ")
print(f"Hello, {name}!")

# Task 2
year = int(input("In which year were you born? "))
print(f"In 2030 you will be {2030 - year} years old.")

# Task 3
n = int(input("Type a whole number: "))
if n < 0:
    print("negative")
elif n == 0:
    print("zero")
else:
    print("positive")

# Task 4
n = int(input("Type a whole number: "))
if n % 2 == 0:
    print("even")
else:
    print("odd")
