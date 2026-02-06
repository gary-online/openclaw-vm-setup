# OpenClaw VM Setup

Complete, organized setup for deploying OpenClaw in a Docker container inside a KVM/QEMU VM.

## Project Structure

```
openclaw-vm-setup/
├── setup.sh                    # Interactive setup wizard
├── scripts/
│   ├── host/                   # Scripts to run on Debian host
│   │   ├── setup-docker-local.sh
│   │   ├── setup-kvm-qemu.sh
│   │   └── create-ubuntu-vm.sh
│   └── vm/                     # Scripts to run inside VM
│       ├── install-docker-in-vm.sh
│       └── deploy-openclaw.sh
├── config/
│   └── openclaw-docker-compose.yml
├── iso/                        # Ubuntu ISO downloads here
└── docs/
    └── README-openclaw-setup.md  # Detailed documentation
```

## Quick Start

### Option 1: Interactive Setup (Recommended)

```bash
cd openclaw-vm-setup
chmod +x setup.sh
./setup.sh
```

Follow the interactive menu to complete each step.

### Option 2: Manual Setup

#### 1. Install Docker on Host
```bash
cd openclaw-vm-setup/scripts/host
chmod +x setup-docker-local.sh
./setup-docker-local.sh
newgrp docker
```

#### 2. Install KVM/QEMU
```bash
chmod +x setup-kvm-qemu.sh
./setup-kvm-qemu.sh
newgrp libvirt
```

#### 3. Create Ubuntu VM
```bash
chmod +x create-ubuntu-vm.sh
./create-ubuntu-vm.sh
```

Follow Ubuntu installation wizard.

#### 4. Setup VM (After Ubuntu Installation)

Get VM IP:
```bash
sudo virsh domifaddr openclaw-vm
```

Transfer scripts to VM:
```bash
cd ../..  # Back to openclaw-vm-setup
scp scripts/vm/* username@VM_IP:~/
scp config/openclaw-docker-compose.yml username@VM_IP:~/
```

SSH into VM and install Docker:
```bash
ssh username@VM_IP
chmod +x install-docker-in-vm.sh
./install-docker-in-vm.sh
newgrp docker
```

Deploy OpenClaw:
```bash
chmod +x deploy-openclaw.sh
./deploy-openclaw.sh
```

#### 5. Access OpenClaw

Open browser to: `http://VM_IP:8080`

## Documentation

For detailed instructions, troubleshooting, and management commands:
- See `docs/README-openclaw-setup.md`
- Run `./setup.sh` and select option 6

## VM Management

```bash
# View all VMs
sudo virsh list --all

# Start VM
sudo virsh start openclaw-vm

# Stop VM
sudo virsh shutdown openclaw-vm

# Get VM IP
sudo virsh domifaddr openclaw-vm

# Connect to console
sudo virsh console openclaw-vm
# Exit console: Ctrl + ]
```

## Container Management (Inside VM)

```bash
# View status
docker compose ps

# View logs
docker compose logs -f

# Restart
docker compose restart

# Stop
docker compose stop

# Update OpenClaw
docker compose pull
docker compose up -d
```

## Configuration

Edit `config/openclaw-docker-compose.yml` to customize:
- Port mappings
- Resource limits
- Volume mounts
- Environment variables

## Support

For issues or questions, refer to the detailed documentation in `docs/README-openclaw-setup.md`
