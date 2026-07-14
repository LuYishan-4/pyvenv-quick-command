#!/bin/bash


ENV_DIR=".venv"

if [ $# -gt 0 ]; then
    case "$1" in
        "-v"|"--version")
            if [ -d "$ENV_DIR" ]; then
                LOCAL_VER=$("./$ENV_DIR/bin/python" --version 2>&1)
                echo "venv version: $LOCAL_VER"
            else
                SYS_VER=$(python --version 2>&1)
                echo " System Python version: $SYS_VER (No local .venv found)"
            fi
            exit 0
            ;;
    esac

    if [ ! -d "$ENV_DIR" ]; then
        echo "Error: No virtual environment found in this directory."
        echo " Run 'source pyvenv' first to create one."
        exit 1
    fi

    LOCAL_PIP="./$ENV_DIR/bin/pip"

    case "$1" in
        "-pip")
            if [ "$2" = "install" ]; then
                shift 2
                if [ $# -eq 0 ]; then
                    echo " Error: Please specify the package name."
                    echo " Example: pyvenv -pip install requests"
                    exit 1
                fi
                echo " Installing packages inside venv: $*..."
                $LOCAL_PIP install "$@"
            else
                echo " Usage: pyvenv -pip install <package_name>"
                exit 1
            fi
            ;;
        "init")
            echo " Upgrading pip and installing essential tools (wheel, ruff) inside venv..."
            $LOCAL_PIP install --upgrade pip wheel ruff
            ;;
        "save")
            echo "Exporting package list to requirements.txt..."
            $LOCAL_PIP freeze > requirements.txt
            ;;
        "load")
            if [ -f "requirements.txt" ]; then
                echo "Installing packages from requirements.txt..."
                $LOCAL_PIP install -r requirements.txt
            else
                echo "Warning: 'requirements.txt' not found in this directory."
            fi
            ;;
        *)
            echo "Unknown command: $1"
            echo "Available commands: -pip install, init, save, load, -v, --version"
            exit 1
            ;;
    esac
    exit 0
fi

if [ -n "$VIRTUAL_ENV" ]; then
    echo " Deactivating virtual environment..."
    deactivate
else
    if [ -d "$ENV_DIR" ]; then
        echo "Existing environment found. Activating..."
        source "$ENV_DIR/bin/activate"
    else
        read -p "No venv found. Create and activate '$ENV_DIR' here? (y/N): " choice
        case "$choice" in 
            [yY][eE][sS]|[yY]) 
                echo "Creating Python virtual environment..."
                python -m venv "$ENV_DIR"
                source "$ENV_DIR/bin/activate"
                echo "Upgrading base components..."
                ./$ENV_DIR/bin/pip install --upgrade pip wheel
                echo "Ready!"
                ;;
            *)
                echo "Operation cancelled."
                ;;
        esac
    fi
fi
