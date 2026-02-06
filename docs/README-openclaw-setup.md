# OpenClaw Docker Container Setup in VM

Complete guide to setting up OpenClaw in a Docker container inside a KVM/QEMU VM.

## Overview

This setup involves:
1. Installing Docker on your local Debian 13 system
2. Installing KVM/QEMU for virtualization
3. Creating an Ubuntu 22.04 VM
4. Installing Docker inside the VM
5. Deploying OpenClaw container in the VM

## Step 1: Install Docker Locally

Run the Docker installation script:

```bash
chmod +x setup-docker-local.sh
./setup-docker-local.sh
```

After installation, **log out and log back in** or run:
```bash
newgrp docker
```

Verify installation:
```bash
docker --version
docker run hello-world
```

## Step 2: Install KVM/QEMU

Run the KVM/QEMU installation script:

```bash
chmod +x setup-kvm-qemu.sh
./setup-kvm-qemu.sh
```

After installation, **log out and log back in** or run:
```bash
newgrp libvirt
```

Verify installation:
```bash
virsh list --all
```

## Step 3: Create Ubuntu 22.04 VM

Run the VM creation script:

```bash
chmod +x create-ubuntu-vm.sh
./create-ubuntu-vm.sh
```

This will:
- Download Ubuntu 22.04 ISO (if not present)
- Create a VM with 4GB RAM, 2 CPUs, and 20GB disk
- Start the installation process

### VM Installation

Follow the Ubuntu installation prompts:
1. Choose language and keyboard layout
2. Select "Ubuntu Server (minimized)" for a lighter installation
3. Configure network (DHCP is fine)
4. Set up disk partitioning (use entire disk)
5. Create a user account
6. Install OpenSSH server (recommended for easier access)
7. Complete installation and reboot

### Access the VM

Connect to VM console:
```bash
sudo virsh console openclaw-vm
```

(Press Enter if you see a blank screen)

To exit the console: `Ctrl + ]`

### Get VM IP Address

Inside the VM, run:
```bash
ip addr show
```

Look for the IP address (usually starts with 192.168.x.x)

### SSH Access (Recommended)

From your host machine:
```bash
ssh username@VM_IP_ADDRESS
```

## Step 4: Install Docker in the VM

Transfer the installation script to the VM:

```bash
# From host machine
scp install-docker-in-vm.sh username@VM_IP_ADDRESS:~/
```

Inside the VM, run:
```bash
chmod +x install-docker-in-vm.sh
./install-docker-in-vm.sh
newgrp docker
```

Verify Docker installation:
```bash
docker --version
docker run hello-world
```

## Step 5: Deploy OpenClaw Container

Transfer the deployment script to the VM:

```bash
# From host machine
scp deploy-openclaw.sh username@VM_IP_ADDRESS:~/
scp openclaw-docker-compose.yml username@VM_IP_ADDRESS:~/
```

Inside the VM, run:
```bash
chmod +x deploy-openclaw.sh
./deploy-openclaw.sh
```

## Access OpenClaw

### From inside the VM:
```bash
curl http://localhost:8080
```

### From your host machine:
```bash
curl http://VM_IP_ADDRESS:8080
```

### From your browser:
Open: `http://VM_IP_ADDRESS:8080`

## VM Management Commands

### Basic VM operations:
```bash
sudo virsh list --all              # List all VMs
sudo virsh start openclaw-vm       # Start VM
sudo virsh shutdown openclaw-vm    # Graceful shutdown
sudo virsh destroy openclaw-vm     # Force stop
sudo virsh reboot openclaw-vm      # Reboot VM
sudo virsh console openclaw-vm     # Connect to console
```

### VM information:
```bash
sudo virsh dominfo openclaw-vm     # VM details
sudo virsh domifaddr openclaw-vm   # VM IP address
```

## Docker Container Management (Inside VM)

```bash
cd ~/openclaw

# View running containers
docker compose ps

# View logs
docker compose logs -f

# Restart container
docker compose restart

# Stop container
docker compose stop

# Start container
docker compose start

# Update OpenClaw (pull latest image and restart)
docker compose pull
docker compose up -d

# Stop and remove everything
docker compose down

# Stop and remove including data
docker compose down -v
```

## Troubleshooting

### Can't connect to VM
- Check VM is running: `sudo virsh list --all`
- Start VM if needed: `sudo virsh start openclaw-vm`
- Check VM IP: `sudo virsh domifaddr openclaw-vm`

### Docker permission denied
- Ensure user is in docker group: `groups`
- If not, run: `sudo usermod -aG docker $USER && newgrp docker`

### Container not accessible from host
- Check container is running: `docker compose ps`
- Check port binding: `docker compose ps`
- Ensure VM firewall allows port 8080:
  ```bash
  sudo ufw allow 8080
  ```

### OpenClaw not starting
- Check logs: `docker compose logs -f`
- Verify image pulled correctly: `docker images`
- Try pulling manually: `docker pull ghcr.io/openclaw/openclaw:latest`

## Configuration

Edit `docker-compose.yml` to customize:
- Port mappings
- Resource limits (CPU, memory)
- Volume mounts
- Environment variables

After making changes:
```bash
docker compose down
docker compose up -d
```

## Notes

- The VM will use NAT networking by default (can access internet and host can access VM)
- OpenClaw data is persisted in a Docker volume
- To backup data: `docker compose down && docker run --rm -v openclaw-data:/data -v $(pwd):/backup ubuntu tar czf /backup/openclaw-backup.tar.gz -C /data .`
- To restore data: Extract backup to volume location
