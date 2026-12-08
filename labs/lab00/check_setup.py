# Checks that your Python setup is ready for the CS labs.
# Run it with the ▶ button. You do not need to understand this code yet.

import subprocess
import sys
from pathlib import Path

GREEN = "\033[92m"
RED = "\033[91m"
RESET = "\033[0m"

ok_count = 0


def ok(text):
    global ok_count
    ok_count += 1
    print(GREEN + "✓ " + RESET + text)


def fail(text, fix):
    print(RED + "✗ " + RESET + text)
    print("    → " + fix)


print("Checking your setup …")
print(f"This Python is: {sys.executable}\n")

# 1. Python version
version = sys.version_info
if version >= (3, 10):
    ok(f"Python {version.major}.{version.minor}.{version.micro}")
else:
    fail(f"Python {version.major}.{version.minor} is too old",
         "Click the Python version at the bottom right of VS Code and choose a "
         "newer one. If there is none, install Python again (see Part 1).")

# 2. Pillow — installed for exactly this Python if it is missing
try:
    import PIL
    ok(f"Pillow {PIL.__version__}")
except ImportError:
    print("Pillow is not installed for this Python.")
    answer = input("Install it now? (y/n) ").strip().lower()
    if answer == "y":
        print("Installing Pillow, please wait …\n")
        result = subprocess.run([sys.executable, "-m", "pip", "install", "pillow"])
        print()
        if result.returncode == 0:
            ok("Pillow installed")
        else:
            fail("Pillow could not be installed",
                 "Read the error message above and ask your teacher.")
    else:
        fail("Pillow is missing", "Run this file again and answer y.")

# 3. Running inside the lab repository
here = Path(__file__).resolve().parent.parent
if (here / ".git").exists():
    ok(f"Lab repository found: {here.name}")
else:
    fail("This file is not inside a git repository",
         "Clone your lab repository from GitHub (see Part 2) and open that "
         "folder in VS Code. Downloading it as a ZIP file does not work.")

print()
if ok_count == 3:
    print("Your setup is complete. Well done!")
else:
    print("Fix the problems marked with ✗ and run this file again.")