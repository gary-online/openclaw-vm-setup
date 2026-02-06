#!/bin/bash
# Main setup script for OpenClaw VM deployment
# This script orchestrates the entire setup process

set -e

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOST_SCRIPTS_DIR="$SCRIPT_DIR/scripts/host"
VM_SCRIPTS_DIR="$SCRIPT_DIR/scripts/vm"
CONFIG_DIR="$SCRIPT_DIR/config"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

print_header() {
    echo -e "${BLUE}===================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}===================================${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

check_step_completed() {
    local step=$1
    local check_command=$2
    
    if eval "$check_command" &>/dev/null; then
        return 0
    else
        return 1
    fi
}

# Main menu
show_menu() {
    clear
    print_header "OpenClaw VM Setup - Main Menu"
    echo ""
    echo "Project Structure:"
    echo "  openclaw-vm-setup/"
    echo "  ├── scripts/"
    echo "  │   ├── host/      (Run on your Debian system)"
    echo "  │   └── vm/        (Run inside the Ubuntu VM)"
    echo "  ├── config/        (Configuration files)"
    echo "  ├── iso/           (VM installation media)"
    echo "  └── docs/          (Documentation)"
    echo ""
    echo "Setup Steps:"
    echo ""
    
    # Check Docker on host
    if check_step_completed "docker" "docker --version"; then
        print_success "1. Install Docker on host (Completed)"
    else
        echo "  1. Install Docker on host"
    fi
    
    # Check KVM/QEMU
    if check_step_completed "kvm" "virsh --version"; then
        print_success "2. Install KVM/QEMU (Completed)"
    else
        echo "  2. Install KVM/QEMU"
    fi
    
    # Check VM exists
    if check_step_completed "vm" "sudo virsh list --all | grep openclaw-vm"; then
        print_success "3. Create Ubuntu VM (Completed)"
    else
        echo "  3. Create Ubuntu VM"
    fi
    
    echo "  4. Setup Docker in VM (Manual - see docs)"
    echo "  5. Deploy OpenClaw in VM (Manual - see docs)"
    echo ""
    echo "  6. View Documentation"
    echo "  7. Quick Start Guide"
    echo "  0. Exit"
    echo ""
}

install_docker() {
    print_header "Installing Docker on Host"
    chmod +x "$HOST_SCRIPTS_DIR/setup-docker-local.sh"
    "$HOST_SCRIPTS_DIR/setup-docker-local.sh"
    echo ""
    print_warning "Please run 'newgrp docker' or log out and back in before continuing"
    read -p "Press Enter to continue..."
}

install_kvm() {
    print_header "Installing KVM/QEMU"
    chmod +x "$HOST_SCRIPTS_DIR/setup-kvm-qemu.sh"
    "$HOST_SCRIPTS_DIR/setup-kvm-qemu.sh"
    echo ""
    print_warning "Please run 'newgrp libvirt' or log out and back in before continuing"
    read -p "Press Enter to continue..."
}

create_vm() {
    print_header "Creating Ubuntu 22.04 VM"
    chmod +x "$HOST_SCRIPTS_DIR/create-ubuntu-vm.sh"
    "$HOST_SCRIPTS_DIR/create-ubuntu-vm.sh"
    echo ""
    print_info "VM creation initiated. Follow the Ubuntu installation wizard."
    read -p "Press Enter to continue..."
}

view_docs() {
    print_header "Documentation"
    if command -v less &> /dev/null; then
        less "$SCRIPT_DIR/docs/README-openclaw-setup.md"
    else
        cat "$SCRIPT_DIR/docs/README-openclaw-setup.md"
    fi
}

quick_start() {
    print_header "Quick Start Guide"
    cat << 'EOF'

QUICK START GUIDE
==================

1. HOST SETUP (Run these on your Debian system):
   
   a) Install Docker:
      ./setup.sh
      Select option 1, then run: newgrp docker
   
   b) Install KVM/QEMU:
      ./setup.sh
      Select option 2, then run: newgrp libvirt
   
   c) Create VM:
      ./setup.sh
      Select option 3 and follow Ubuntu installation

2. VM SETUP (After VM is installed and running):
   
   a) Get VM IP address:
      sudo virsh domifaddr openclaw-vm
   
   b) Transfer scripts to VM:
      cd openclaw-vm-setup
      scp scripts/vm/* username@VM_IP:~/
      scp config/openclaw-docker-compose.yml username@VM_IP:~/
   
   c) SSH into VM:
      ssh username@VM_IP
   
   d) Inside VM - Install Docker:
      chmod +x install-docker-in-vm.sh
      ./install-docker-in-vm.sh
      newgrp docker
   
   e) Inside VM - Deploy OpenClaw:
      chmod +x deploy-openclaw.sh
      ./deploy-openclaw.sh

3. ACCESS OPENCLAW:
   
   Open browser to: http://VM_IP:8080

For detailed instructions, see docs/README-openclaw-setup.md

EOF
    read -p "Press Enter to continue..."
}

# Main loop
while true; do
    show_menu
    read -p "Select an option: " choice
    
    case $choice in
        1)
            install_docker
            ;;
        2)
            install_kvm
            ;;
        3)
            create_vm
            ;;
        4)
            print_info "Docker installation in VM must be done manually."
            print_info "Transfer scripts/vm/install-docker-in-vm.sh to your VM and run it."
            print_info "See option 7 (Quick Start Guide) for details."
            read -p "Press Enter to continue..."
            ;;
        5)
            print_info "OpenClaw deployment must be done inside the VM."
            print_info "Transfer scripts/vm/deploy-openclaw.sh to your VM and run it."
            print_info "See option 7 (Quick Start Guide) for details."
            read -p "Press Enter to continue..."
            ;;
        6)
            view_docs
            ;;
        7)
            quick_start
            ;;
        0)
            print_info "Exiting setup"
            exit 0
            ;;
        *)
            print_error "Invalid option"
            sleep 1
            ;;
    esac
done
