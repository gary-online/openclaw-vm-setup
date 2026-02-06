#!/bin/bash
# Script to install KVM/QEMU on Debian 13

set -e

echo "Installing KVM/QEMU on Debian 13..."

# Check for virtualization support
echo "Checking CPU virtualization support..."
if grep -E 'vmx|svm' /proc/cpuinfo > /dev/null; then
    echo "CPU supports virtualization"
else
    echo "WARNING: CPU may not support virtualization. Check BIOS settings."
fi

# Update package index
echo "Updating package index..."
sudo apt-get update

# Install KVM/QEMU and related tools
echo "Installing KVM/QEMU packages..."
sudo apt-get install -y \
    qemu-kvm \
    libvirt-daemon-system \
    libvirt-clients \
    bridge-utils \
    virtinst \
    virt-manager \
    virt-viewer \
    libguestfs-tools

# Add user to libvirt groups
echo "Adding user to libvirt and kvm groups..."
sudo usermod -aG libvirt $USER
sudo usermod -aG kvm $USER

# Start and enable libvirtd service
echo "Starting libvirtd service..."
sudo systemctl start libvirtd
sudo systemctl enable libvirtd

# Verify installation
echo "Verifying installation..."
sudo virsh list --all

echo ""
echo "KVM/QEMU installation complete!"
echo ""
echo "IMPORTANT: You need to log out and log back in for group changes to take effect."
echo "Alternatively, run: newgrp libvirt"
echo ""
echo "You can manage VMs with: virt-manager (GUI) or virsh (CLI)"
