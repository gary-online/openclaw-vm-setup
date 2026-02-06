#!/bin/bash
# Script to create Ubuntu 22.04 VM with KVM/QEMU

set -e

VM_NAME="openclaw-vm"
VM_RAM=4096  # 4GB RAM
VM_CPUS=2
VM_DISK_SIZE=20  # 20GB

# Get the script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
ISO_DIR="$PROJECT_ROOT/openclaw-vm-setup/iso"
ISO_PATH="$ISO_DIR/ubuntu-22.04.5-live-server-amd64.iso"
ISO_URL="https://releases.ubuntu.com/22.04.5/ubuntu-22.04.5-live-server-amd64.iso"

# Create ISO directory if it doesn't exist
mkdir -p "$ISO_DIR"

echo "Creating Ubuntu 22.04 VM for OpenClaw..."

# Download Ubuntu ISO if not present
if [ ! -f "$ISO_PATH" ]; then
    echo "Downloading Ubuntu 22.04 ISO..."
    echo "This may take a while..."
    curl -L -o "$ISO_PATH" "$ISO_URL"
else
    echo "Using existing ISO at $ISO_PATH"
fi

# Create VM
echo "Creating VM: $VM_NAME"
echo "  RAM: ${VM_RAM}MB"
echo "  CPUs: $VM_CPUS"
echo "  Disk: ${VM_DISK_SIZE}GB"
echo ""

sudo virt-install \
    --name "$VM_NAME" \
    --ram $VM_RAM \
    --vcpus $VM_CPUS \
    --disk size=$VM_DISK_SIZE \
    --os-variant ubuntu22.04 \
    --network network=default \
    --graphics none \
    --console pty,target_type=serial \
    --location "$ISO_PATH" \
    --extra-args 'console=ttyS0,115200n8 serial'

echo ""
echo "VM creation initiated!"
echo ""
echo "You can connect to the VM console with:"
echo "  sudo virsh console $VM_NAME"
echo ""
echo "Manage the VM with:"
echo "  sudo virsh list --all          # List VMs"
echo "  sudo virsh start $VM_NAME      # Start VM"
echo "  sudo virsh shutdown $VM_NAME   # Shutdown VM"
echo "  sudo virsh destroy $VM_NAME    # Force stop VM"
