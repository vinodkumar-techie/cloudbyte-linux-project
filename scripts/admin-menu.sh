
#!/bin/bash
#
# Author: Vinod Kumar
# Date: 2026-12-04
# Purpose: Provide a central menu to manage CloudByte administration tools.
# Usage: sudo ./scripts/admin-menu.sh
#

set -eo pipefail

# Display help information
show_help() {
    echo "Usage: sudo ./scripts/admin-menu.sh"
    echo
    echo "CloudByte Admin Menu"
    echo "A central menu for running CloudByte administration tools."
    echo
    echo "Options:"
    echo "  -h, --help    Display this help message"
}

# Allow help without requiring root privileges
if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
    show_help
    exit 0
fi

# Require root privileges for administration tools
if [[ "$EUID" -ne 0 ]]; then
    echo "Error: This menu must be run as root. Please use sudo." >&2
    exit 1
fi

# Locate the scripts directory relative to this script
TOOLS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Confirm that the tools directory exists
if [[ ! -d "$TOOLS_DIR" ]]; then
    echo "Error: Tools directory does not exist: $TOOLS_DIR" >&2
    exit 1
fi

# Run a tool only if its script exists
run_tool() {
    local script_name="$1"
    shift

    if [[ -f "$TOOLS_DIR/$script_name" ]]; then
        echo
        echo "Running $script_name..."
        "$TOOLS_DIR/$script_name" "$@" || {
            echo "Warning: $script_name encountered an error."
        }
    else
        echo "Error: $script_name isn't installed."
    fi
}

# Display the menu repeatedly until the user exits
while true; do
    echo
    echo "======================================"
    echo "       CLOUDBYTE ADMIN MENU"
    echo "======================================"
    echo "1. Onboard a new user"
    echo "2. Run shared-folder backup"
    echo "3. Preview backup cleanup"
    echo "4. Generate application logs"
    echo "5. Analyse application logs"
    echo "6. Display system health"
    echo "0. Exit"
    echo "======================================"

    read -r -p "Enter your choice: " choice || break

    case "$choice" in
        1)
            run_tool "onboard-user.sh"
            ;;
        2)
            run_tool "backup-shared.sh"
            ;;
        3)
            run_tool "cleanup-backups.sh" "--preview"
            ;;
        4)
            run_tool "log-generator.sh"
            ;;
        5)
            run_tool "analyse-logs.sh"
            ;;
        6)
            run_tool "system-health.sh"
            ;;
        0)
            echo "Exiting CloudByte Admin Menu. Goodbye!"
            break
            ;;
        *)
            echo "Invalid choice. Please select a number from 0 to 6."
            ;;
    esac
done
