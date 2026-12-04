# Checks that your Python setup is ready for the CS labs.
# Run it with the ▶ button. You do not need to understand this code yet.

import sys
import platform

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


print("Checking your setup …\n")

# 1. Python version
version = sys.version_info
if version >= (3, 10):
    ok(f"Python {version.major}.{version.minor}.{version.micro}")
else:
    fail(f"Python {version.major}.{version.minor} is too old",
         "Install the latest Python from python.org (see Part 1).")

# 2. Pillow
try:
    import PIL
    ok(f"Pillow {PIL.__version__}")
except ImportError:
    command = "python3" if platform.system() == "Darwin" else "python"
    fail("Pillow is not installed for this Python",
         f"Run '{command} -m pip install pillow' in the VS Code terminal (see Part 4).")

# 3. Running inside the lab repository
try:
    from pathlib import Path
    here = Path(__file__).resolve().parent.parent
    if (here / ".git").exists():
        ok(f"Lab repository found: {here.name}")
    else:
        fail("This file is not inside a git repository",
             "Clone your lab repository from GitHub and open that folder in VS Code.")
except Exception:
    fail("Could not check the repository", "Ask your teacher.")

print()
if ok_count == 3:
    print("Your setup is complete. Well done!")
else:
    print("Fix the problems marked with ✗ and run this file again.")
