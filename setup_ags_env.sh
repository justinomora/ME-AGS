#!/bin/bash

# AGS Demo Environment Setup Script
# Run this after each VM login to restore your environment

set -e  # Exit on any error

echo "=== Setting up AGS Demo Environment ==="

# 1. Create demos folder
echo "Creating ~/ags_demos folder..."
mkdir -p ~/ags_demos

# 2. Copy demo contents from source (excluding venv folders)
echo "Copying demo files from /media/simplilearnagenticailab..."
rsync -a --exclude='venv' --exclude='.venv' --exclude='*venv*' /media/simplilearnagenticailab/ ~/ags_demos/

# 3. Set permissions (read/write for user)
echo "Setting permissions..."
chmod -R u+rw ~/ags_demos

# 4. Create Python virtual environment
echo "Creating Python virtual environment at ~/myvenv..."
python3 -m venv ~/myvenv

# 5. Activate virtual environment and install requirements
echo "Activating virtual environment..."
source ~/myvenv/bin/activate

# Install requirements if file exists
DEMO_PATH=~/ags_demos/SimplilearnAgenticAILab/"Agentic AI"/Demos

# Find and install from the first requirements.txt found
REQUIREMENTS_FILE=$(find ~/ags_demos -name "requirements.txt" -type f 2>/dev/null | head -n 1)
if [ -n "$REQUIREMENTS_FILE" ]; then
    echo "Found requirements file: $REQUIREMENTS_FILE"
    echo "Installing requirements..."
    pip install --progress-bar on -r "$REQUIREMENTS_FILE"
else
    echo "No requirements.txt found in ~/ags_demos"
fi

# 6. Change to demo directory
echo "Changing to demo directory..."
cd "$DEMO_PATH"

# 7. Configure VS Code to use our venv as default Python interpreter
echo "Configuring VS Code Python interpreter..."
mkdir -p .vscode
cat > .vscode/settings.json << 'EOF'
{
    "python.defaultInterpreterPath": "~/myvenv/bin/python",
    "python.terminal.activateEnvironment": true
}
EOF

# 8. Install VS Code Python extension
echo "Installing VS Code Python extension..."
code --install-extension ms-python.python

# 9. Open VS Code in this path
echo "Opening VS Code..."
code .


echo ""
echo "=== Setup Complete ==="
echo "Virtual environment is active: ~/myvenv"
echo "Working directory: $DEMO_PATH"

# Add venv activation to .bashrc if not already present
BASHRC_LINE="source ~/myvenv/bin/activate"
if ! grep -qF "$BASHRC_LINE" ~/.bashrc 2>/dev/null; then
    echo "" >> ~/.bashrc
    echo "# Auto-activate AGS virtual environment" >> ~/.bashrc
    echo "$BASHRC_LINE" >> ~/.bashrc
    echo "Added venv activation to ~/.bashrc"
else
    echo "venv activation already in ~/.bashrc"
fi

echo ""
echo "New terminals will automatically activate the venv."
