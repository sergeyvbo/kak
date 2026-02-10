# kak - Natural Language to PowerShell CLI Tool

`kak` is a command-line tool that converts natural language task descriptions into PowerShell commands using ChatGPT.

## Features

- Accepts task descriptions in any language (English, Russian, etc.)
- Uses OpenAI's GPT-4 to generate accurate PowerShell commands
- Simple, lightweight CLI tool
- Cross-platform support (Windows, macOS, Linux)

## Installation

### Prerequisites

- Rust toolchain (install from https://rustup.rs/)
- OpenAI API key

### Build and Install

1. Clone or download this project
2. Navigate to the project directory
3. Build the release version:
   ```bash
   cargo build --release
   ```
4. The executable will be in `target/release/kak.exe` (Windows) or `target/release/kak` (Unix)

### Make it globally available

**Windows (PowerShell):**
```powershell
# Copy to a directory in your PATH, for example:
Copy-Item .\target\release\kak.exe C:\Windows\System32\
# Or add the target\release directory to your PATH
```

**Linux/macOS:**
```bash
# Copy to /usr/local/bin
sudo cp target/release/kak /usr/local/bin/
# Make it executable
sudo chmod +x /usr/local/bin/kak
```

### Configure API Key

Create a file named `.kak` in your home directory with your OpenAI API key:

**Windows (PowerShell):**
```powershell
echo "your-api-key-here" > ~\.kak
```

**Linux/macOS:**
```bash
echo "your-api-key-here" > ~/.kak
```

## Usage

```bash
kak "task description in natural language"
```

### Examples

**English:**
```bash
kak "find all txt files in current directory"
# Output: Get-ChildItem -Path "." -Filter "*.txt"
```

**Russian:**
```bash
kak "найти рекурсивно поддиректорию с именем FindMe в текущей папке"
# Output: Get-ChildItem -Path "." -Recurse -Directory -Filter "FindMe"
```

**More examples:**
```bash
kak "list all processes using more than 100MB of memory"
kak "get the current date and time"
kak "delete all files older than 30 days in the temp folder"
kak "check if port 8080 is in use"
```

## How It Works

1. You provide a task description in natural language
2. `kak` sends your description to OpenAI's ChatGPT API
3. ChatGPT returns the appropriate PowerShell command
4. `kak` displays the command (you can copy or execute it)

## Tips

- Be specific in your task descriptions for better results
- The tool outputs only the command - you decide whether to execute it
- You can pipe the output: `$(kak "your task") | Invoke-Expression` to execute directly (use with caution!)

## Security Notes

- Your API key is stored in plain text in `~/.kak` - ensure appropriate file permissions
- Always review commands before executing them
- The tool sends your task descriptions to OpenAI's API

## License

MIT
