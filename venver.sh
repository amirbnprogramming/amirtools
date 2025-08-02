#!/bin/bash

# Function to check if a command exists
command_exists() {
    command -v "$1" &> /dev/null
}

# Check if running on a Debian-based system
if ! command_exists apt; then
    echo "Error: This script is designed for Debian-based systems (e.g., Ubuntu). Please use a compatible system."
    exit 1
fi

# Check if python3 is installed
if ! command_exists python3; then
    echo "Python3 is not installed."
    read -p "Enter the Python version to install (e.g., 3.10, 3.11, leave blank for default): " python_version

    # Set default Python version if none provided
    if [ -z "$python_version" ]; then
        python_version="3"
    fi

    # Install Python and python3-venv
    echo "Installing python${python_version} and python${python_version}-venv..."
    sudo apt update
    if sudo apt install -y "python${python_version}" "python${python_version}-venv"; then
        echo "Python ${python_version} and python3-venv installed successfully."
    else
        echo "Error: Failed to install Python ${python_version} or python3-venv."
        exit 1
    fi
else
    # Check if python3-venv is installed
    if ! python3 -m venv --help &> /dev/null; then
        echo "python3-venv is not installed."
        python_version=$(python3 --version | cut -d' ' -f2 | cut -d'.' -f1-2)
        echo "Installing python${python_version}-venv..."
        sudo apt update
        if sudo apt install -y "python${python_version}-venv"; then
            echo "python${python_version}-venv installed successfully."
        else
            echo "Error: Failed to install python3-venv."
            exit 1
        fi
    fi
fi

# Prompt user for virtual environment name
read -p "Enter the virtual environment name: " venv_name

# Validate virtual environment name
if [ -z "$venv_name" ]; then
    echo "Error: Virtual environment name cannot be empty."
    exit 1
fi

# Prompt user for directory path
read -p "Enter the directory path (absolute path, e.g., /home/user/project): " venv_dir

# Validate directory path
if [ -z "$venv_dir" ]; then
    echo "Error: Directory path cannot be empty."
    exit 1
fi

# Check if directory exists, create if it doesn't
if [ ! -d "$venv_dir" ]; then
    echo "Directory does not exist. Creating $venv_dir..."
    mkdir -p "$venv_dir"
fi

# Navigate to the specified directory
cd "$venv_dir" || { echo "Error: Failed to navigate to $venv_dir"; exit 1; }

# Create the virtual environment
echo "Creating virtual environment '$venv_name' in $venv_dir..."
python3 -m venv "$venv_name"

# Check if virtual environment was created successfully
if [ -d "$venv_name" ]; then
    echo "Virtual environment '$venv_name' created successfully."
else
    echo "Error: Failed to create virtual environment."
    exit 1
fi

# Activate the virtual environment
echo "Activating virtual environment..."
source "$venv_name/bin/activate"

# Verify activation
if [ "$VIRTUAL_ENV" ]; then
    echo "Virtual environment '$venv_name' is now active."
    echo "Python path: $(which python3)"
else
    echo "Error: Failed to activate virtual environment."
    exit 1
fi

# Keep the terminal open in the activated environment
echo "You are now in the virtual environment. Type 'deactivate' to exit."