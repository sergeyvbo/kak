# Quick Start Guide for kak

## What You Need

1. **Rust** (programming language toolchain)
   - Windows/macOS/Linux: https://rustup.rs/
   - Follow the installer instructions and restart your terminal

2. **OpenAI API Key**
   - Sign up at https://platform.openai.com/
   - Go to API Keys section and create a new key
   - Copy the key (starts with `sk-...`)

## Installation Steps

### Step 1: Install Rust
Visit https://rustup.rs/ and follow the instructions for your OS.

**Windows:** Download and run `rustup-init.exe`
**macOS/Linux:** Run in terminal:
```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

After installation, close and reopen your terminal.

### Step 2: Build and Install kak

**Windows (PowerShell):**
```powershell
cd path\to\kak
.\install.ps1
```

**Linux/macOS:**
```bash
cd path/to/kak
./install.sh
```

The script will:
- Build the executable
- Install it to your chosen location
- Optionally set up your API key

### Step 3: Configure API Key (if not done during install)

**Windows:**
```powershell
echo "sk-your-actual-api-key-here" > ~\.kak
```

**Linux/macOS:**
```bash
echo "sk-your-actual-api-key-here" > ~/.kak
```

## Usage Examples

```bash
# English
kak "list all running processes"
kak "find files larger than 100MB"
kak "get today's date"

# Russian
kak "показать все процессы"
kak "найти все файлы с расширением .log"

# Any language!
kak "すべてのtxtファイルを見つける"
```

## Troubleshooting

**"cargo: command not found"**
- Rust isn't installed or terminal hasn't been restarted after installation

**"Could not read API key from ~/.kak"**
- Create the `.kak` file with your API key (see Step 3)

**"API request failed with status 401"**
- Your API key is invalid or expired - check it at platform.openai.com

**"kak: command not found" after installation**
- Restart your terminal
- Check if the installation path is in your PATH environment variable

## How It Works

```
You type: kak "find all txt files"
    ↓
kak sends to ChatGPT: "Convert this task to PowerShell: find all txt files"
    ↓
ChatGPT returns: Get-ChildItem -Filter "*.txt"
    ↓
kak displays: Get-ChildItem -Filter "*.txt"
```

You can then:
- Copy and paste the command
- Verify it looks correct
- Execute it in PowerShell

## Advanced Usage

**Execute directly (use with caution!):**
```powershell
# PowerShell
kak "get current directory" | Invoke-Expression

# Bash (if using pwsh)
eval $(kak "get current directory")
```

**Save to variable:**
```powershell
$cmd = kak "list all services"
# Review it
Write-Host $cmd
# Execute if it looks good
Invoke-Expression $cmd
```

## Cost

Each request to ChatGPT costs a small amount (typically $0.001-0.01 per request depending on the model). Monitor your usage at platform.openai.com.

## Support

For issues or questions:
- Check the README.md file
- Review your API key and Rust installation
- Ensure you have internet connectivity
