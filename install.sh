#!/bin/bash

# kak Installation Script for Linux/macOS

set -e

echo "Installing kak - Natural Language to PowerShell CLI Tool"

# Check if Rust is installed
if ! command -v cargo &> /dev/null; then
    echo "Rust is not installed. Installing rustup..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    source "$HOME/.cargo/env"
fi

# Build the project
echo "Building kak..."
cargo build --release

echo "Build successful!"

# Ask user where to install
echo ""
echo "Where would you like to install kak?"
echo "1. /usr/local/bin (system-wide, requires sudo)"
echo "2. ~/.local/bin (user-only)"
echo "3. Custom location"
read -p "Enter your choice (1-3): " choice

case $choice in
    1)
        echo "Installing to /usr/local/bin (you may be asked for your password)..."
        sudo cp target/release/kak /usr/local/bin/
        sudo chmod +x /usr/local/bin/kak
        echo "Installed to /usr/local/bin/kak"
        ;;
    2)
        mkdir -p ~/.local/bin
        cp target/release/kak ~/.local/bin/
        chmod +x ~/.local/bin/kak
        echo "Installed to ~/.local/bin/kak"
        
        # Check if ~/.local/bin is in PATH
        if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
            echo ""
            echo "Adding ~/.local/bin to your PATH..."
            if [ -f ~/.bashrc ]; then
                echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
                echo "Updated ~/.bashrc"
            fi
            if [ -f ~/.zshrc ]; then
                echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
                echo "Updated ~/.zshrc"
            fi
            echo "Please restart your terminal or run: source ~/.bashrc (or ~/.zshrc)"
        fi
        ;;
    3)
        read -p "Enter full path: " custom_path
        cp target/release/kak "$custom_path"
        chmod +x "$custom_path"
        echo "Installed to $custom_path"
        ;;
    *)
        echo "Invalid choice"
        exit 1
        ;;
esac

# Setup API key
echo ""
read -p "Would you like to setup your OpenAI API key now? (y/n): " setup_key
if [ "$setup_key" = "y" ] || [ "$setup_key" = "Y" ]; then
    read -sp "Enter your OpenAI API key: " api_key
    echo ""
    echo "$api_key" > ~/.kak
    chmod 600 ~/.kak
    echo "API key saved to ~/.kak"
else
    echo "You can setup your API key later by running:"
    echo "  echo \"your-api-key-here\" > ~/.kak"
fi

echo ""
echo "Installation complete! Try it out:"
echo "  kak \"find all txt files\""
