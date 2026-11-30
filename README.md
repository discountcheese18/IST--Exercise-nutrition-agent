# Exercise and Nutrition Agent

## Installation

**Requirements:** Windows 10/11, an internet connection, Python 3.12 (64-bit recommended), Node.js LTS with npm, and a Gemini API key.

The installer checks for Python 3.12 and Node.js/npm and attempts to install missing software using Windows Package Manager (`winget`). Administrator approval may be required. VS Code and Git are not required.

### Step 1: Download

1. Click the green **Code** button on GitHub.
2. Select **Download ZIP**.
3. Right-click the ZIP file and select **Extract All**. Do not run the installer from inside the ZIP.

### Step 2: Obtain a Gemini API key

1. Open [Google AI Studio](https://aistudio.google.com/apikey).
2. Sign in with your Google account.
3. Create and copy an API key. Free-tier access is subject to Google's availability and limits.

### Step 3: Install

1. Open the extracted project folder.
2. Double-click `install.bat`.
3. Approve any prerequisite installation prompts. Paste your Gemini API key when prompted and press Enter.
4. Wait for installation to finish.

### Step 4: Run

1. Double-click `start.bat`.
2. Keep both command prompt windows open.
3. Open **http://localhost:5173** in your browser.

## Troubleshooting

If automatic prerequisite installation fails:

- Install [Python 3.12 for Windows](https://www.python.org/downloads/release/python-31210/) using the 64-bit installer. Enable the PATH and Python launcher options if offered. Other Python versions can remain installed.
- Install [Node.js LTS](https://nodejs.org/en/download) with npm and PATH support.
- Close the installer and double-click `install.bat` again. Restart Windows if newly installed software is still not detected.
- If dependencies fail to install, check your internet connection and the error displayed in the installer. Contact the project maintainer if the error persists. Do not share your API key.

The installer keeps its window open after success or failure so you can read the result. It uses Python 3.12 for the backend virtual environment even if a newer Python version is installed.

## Notes

- The installer saves your API key locally in `backend/.env`. An existing configured key is preserved when reinstalling.
- An internet connection is required for AI features.
- To stop the application, close both command prompt windows.
