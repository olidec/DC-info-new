# Lab 0 — Setting Up Python

In the next semester you will write programs in **Python**. Today you install
everything you need and use Python for the first time. As a bonus, you get a
tool to check your answers when you practice for the test.

This lab is not graded, but you need a working setup for every lab after it.

**By the end of this lab you can:**

- run a Python file in VS Code,
- use Python to check conversions between binary, decimal, and hex,
- look up ASCII codes with Python,
- commit and push your work.

---

## ★ Part 1 — Install Python

### Windows

On Windows, Python is installed with the **Python install manager**.

1. In VS Code, open a terminal (_Terminal → New Terminal_), type `python`,
   and press Enter.
2. The Microsoft Store opens and shows the **Python install manager**. Click
   **Get** (or _Install_) and wait until it has finished.

   > If the Store does not open, use the Store link your teacher posted in
   > Teams, or open the **Microsoft Store** app yourself and search for
   > **Python install manager**. Make sure the publisher is the
   > _Python Software Foundation_.

3. Click **Open** in the Store. A blue PowerShell window opens and asks you a
   few questions. Answer each question with **`y`** and Enter. The two most
   important ones:
   - adding the Python folder to your **PATH**,
   - installing the **latest Python version**.
4. Wait until the installation has finished, then **close VS Code completely**
   and open it again. Only then does VS Code know about the new Python.

### Mac

1. Go to **python.org** → _Downloads_ and download the latest version for
   macOS.
2. Open the downloaded file and click through the installer.

### Check that it worked

Open a terminal in VS Code (_Terminal → New Terminal_) and type:

| Windows            | Mac                 |
| ------------------ | ------------------- |
| `python --version` | `python3 --version` |

You should see something like `Python 3.15.0`. Any version from 3.10 upward is
fine.

> **Tip:** On a Mac, the command is always `python3`, not `python`. Wherever
> these instructions say `python`, Mac users type `python3`.

---

## ★ Part 2 — Set up VS Code and your lab repository

### 2.1 Install the Python extension

1. In VS Code, open the _Extensions_ view (the icon with the four squares on
   the left, or `Ctrl+Shift+X` / `Cmd+Shift+X`).
2. Search for **Python** and install the extension by **Microsoft**.

### 2.2 Create your lab repository from the template

1. Open the link to the template that your teacher posted in Teams:
   `github.com/gymmu-DC-CS/cs-lab-template`. Check the address carefully:
   it must be **github.com**, not _gitthub.com_ or anything similar.
2. Click the green button **Use this template** → **Create a new repository**.
3. **Owner:** the field shows your own username. Click it and choose
   **gymmu-DC-CS** instead.

   > ⚠ **This is the most important step.** If the repository belongs to
   > your own account, your teacher cannot see your work and cannot send you
   > new labs.

4. **Repository name:** `cs-lab-2627-` followed by your first name, all in
   lowercase, for example `cs-lab-2627-anna`. If GitHub says the name already
   exists, ask your teacher.
5. **Visibility:** choose **Private**.
6. Click **Create repository**.
7. **Check:** at the top left of the new page, it must say
   **gymmu-DC-CS / cs-lab-2627-yourname**. If it shows your own username
   instead, follow the steps in 2.3.

### 2.3 Only if the owner is wrong: move the repository

If you created the repository in your own account by mistake, you can move it
to the organization. This is called _transferring ownership_.

1. On the page of your repository, click **Settings** (the tab with the gear
   icon at the top).
2. Scroll all the way down to the red **Danger Zone**.
3. Click **Transfer ownership**.
4. Under _New owner_, choose **Select one of my organizations** and pick
   **gymmu-DC-CS**.
5. Type the name of your repository to confirm, then click
   **I understand, transfer this repository**.
6. **Check:** the top left now says **gymmu-DC-CS / cs-lab-2627-yourname**.

Do this _before_ you clone the repository in 2.4.

### 2.4 Clone the repository

1. On the page of your repository, click the green **Code** button and copy
   the HTTPS address.
2. In VS Code, open the Command Palette (`Ctrl+Shift+P` / `Cmd+Shift+P`),
   type **Git: Clone**, and paste the address.
3. Save the repository in your `Documents/cs-course/` folder.
4. When VS Code asks, click **Open**. You should see the folder `lab00` in
   the Explorer.

### 2.5 Prepare git for new labs (only once)

Before every lab, your teacher adds the new lab folder to your repository.
Run these two commands once in the VS Code terminal, so that getting the new
folder always works, even if you have changes that are not pushed yet:

```
git config --global pull.rebase true
git config --global rebase.autoStash true
```

From now on, click **Sync Changes** in the Source Control view at the
beginning of every lab. The new lab folder then appears in your Explorer.

---

## ★ Part 3 — Your first program

1. Open the file `lab00/hello.py`.
2. Click the **▶ (Run)** button at the top right of the editor.
3. A terminal opens at the bottom and shows the output of the program.

If VS Code asks you to _select an interpreter_, choose the Python version you
have just installed.

Now change the program: replace `"World"` with your own name and run it again.

---

## ★ Part 4 — Install Pillow and check your setup

Later this semester, you will edit images with a library called **Pillow**.
Install it now, so you do not lose time later.

1. Open `lab00/check_setup.py` and run it with the **▶** button.
2. If it says that Pillow is not installed, answer **`y`**. The program
   installs Pillow for exactly the Python that VS Code uses. This can take a
   minute.
3. Run the file again. If you see three green ✓ marks, your setup is
   complete.

---

## ★ Part 5 — Python as a calculator for the test

Python can convert numbers for you. Open `lab00/exam_practice.py` and run it.
Then read the code: each line shows one of these tools.

| You write          | Python answers | What it does                           |
| ------------------ | -------------- | -------------------------------------- |
| `bin(45)`          | `'0b101101'`   | decimal → binary (`0b` means "binary") |
| `int("101101", 2)` | `45`           | binary → decimal                       |
| `hex(200)`         | `'0xc8'`       | decimal → hex (`0x` means "hex")       |
| `int("C8", 16)`    | `200`          | hex → decimal                          |
| `ord("A")`         | `65`           | character → ASCII/Unicode code         |
| `chr(65)`          | `'A'`          | code → character                       |

**Your task:** take your exercise sheets from Lessons 9 and 10. Pick at least
**five** conversions you did by hand and check them with Python. Write each
check into `exam_practice.py` as a new `print(...)` line, under the comment
`# My checks`.

Example:

```python
print("2026 in binary:", bin(2026))
```

> **Remember:** there is no Python in the test. Do the conversion by hand
> first, then use Python to check it.

---

## ★ Part 6 — Commit and push

Commit your changes with a message like `Lab 0: setup done, first checks`
and push them. Check on GitHub that your commit is there.

---

## ◆ Extension — A conversion table

Add this code at the end of `exam_practice.py` and run it:

```python
for n in range(16):
    print(n, format(n, "04b"), format(n, "X"))
```

1. What does the program print? Compare it with the counting table in your
   Lesson 9 notes.
2. What do `"04b"` and `"X"` do? Try `"08b"` and `"02X"` instead.
3. Change the program so it prints the numbers from 0 to 31.

Commit and push.

---

## ◆ Extension — Secret message

Run this code. What is the message?

```python
codes = [0x48, 0x61, 0x76, 0x65, 0x20, 0x66, 0x75, 0x6E, 0x21]
for c in codes:
    print(chr(c), end="")
```

Then write your own secret message as a list of hex codes and send it to the
person next to you. Can they decode it?

---

## ▲ Challenge — Your own ASCII table

Write a program that prints the printable ASCII characters (codes 32 to 126)
with their code in decimal, hex, and binary, like this:

```
 65  41  01000001  A
 66  42  01000010  B
```

_Hint:_ `f"{n:3}"` prints a number with a width of 3 characters.

---

## Troubleshooting

| Problem                                                                                 | Solution                                                                                                                                                                                                                                          |
| --------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Windows: `python` still opens the Microsoft Store after the installation                | Close VS Code completely and open it again. If that does not help, try `py` instead of `python`: it does the same thing.                                                                                                                          |
| Windows: the browser says the downloaded file "may harm your computer"                  | Do not download Python from a website. Install it from the Microsoft Store as described in Part 1. If the Store does not work on your computer, ask your teacher.                                                                                 |
| Windows: the PowerShell window with the questions closed too early, or you answered `n` | Type `py install --configure` in a terminal. The questions appear again.                                                                                                                                                                          |
| Mac: `command not found: python`                                                        | Use `python3` instead of `python`.                                                                                                                                                                                                                |
| `error: externally-managed-environment`                                                 | You are using a different Python (for example from Homebrew). Install Python from python.org and use that one.                                                                                                                                    |
| _Sync Changes_ shows an error about "divergent branches"                                | You skipped Part 2.5. Run the two `git config` commands, then sync again.                                                                                                                                                                         |
| VS Code does not show the ▶ button                                                      | The Python extension is not installed, or the file does not end in `.py`.                                                                                                                                                                         |
| `check_setup.py` shows a red ✗                                                          | Read the line under the ✗: it tells you what to do. The first line of the output shows which Python VS Code uses. If it is not the one you have just installed, click the Python version at the bottom right of VS Code and choose the right one. |
