 #!/bin/bash
 # Lumus OS - VM Test Script
 # Tests ISO in QEMU with KVM acceleration
 
 set -euo pipefail
 
 ISO_PATH="${1:-}"
 
 if [ -z "$ISO_PATH" ] || [ ! -f "$ISO_PATH" ]; then
     echo "Usage: $0 <path-to-iso>"
     echo "Example: $0 live-build/output/lumus-os-*.iso"
     exit 1
 fi
 
 echo "=== Lumus OS VM Test ==="
 echo "ISO: $ISO_PATH"
 echo "Size: $(du -h "$ISO_PATH" | cut -f1)"
 echo "SHA256: $(sha256sum "$ISO_PATH" | cut -d' ' -f1)"
 echo
 
 # Check KVM
 if [ ! -e /dev/kvm ]; then
     echo "ERROR: KVM not available (/dev/kvm missing)"
     echo "Run with --privileged or on bare metal with KVM enabled"
     exit 1
 fi
 
 # Check ISO is UEFI bootable
 if ! file "$ISO_PATH" | grep -q "EFI"; then
     echo "WARNING: ISO may not be UEFI bootable"
 fi
 
 # VM Configuration
 MEMORY="${VM_MEMORY:-4G}"
 CPUS="${VM_CPUS:-4}"
 DISK_SIZE="${VM_DISK_SIZE:-20G}"
 
 # Create temporary disk for install testing
 DISK_IMG="/tmp/lumus-test-${RANDOM}.qcow2"
 qemu-img create -f qcow2 "$DISK_IMG" "$DISK_SIZE" > /dev/null
 
 echo "Starting VM..."
 echo "Memory: $MEMORY"
 echo "CPUs: $CPUS"
 echo "Disk: $DISK_IMG ($DISK_SIZE)"
 echo "Press Ctrl+C to exit"
 echo
 
 # Run QEMU
 qemu-system-x86_64 \
     -enable-kvm \
     -m "$MEMORY" \
     -cpu host \
     -smp "$CPUS" \
     -machine q35,accel=kvm \
     -bios /usr/share/OVMF/OVMF_CODE_4M.fd \
     -drive file="$DISK_IMG",format=qcow2,if=virtio \
     -cdrom "$ISO_PATH" \
     -boot d \
     -device virtio-net-pci,netdev=net0 \
     -netdev user,id=net0,hostfwd=tcp::2222-:22 \
     -device virtio-gpu-pci \
     -display gtk,gl=on \
     -serial stdio \
     -monitor telnet:127.0.0.1:4444,server,nowait \
     -name "Lumus OS Test"
 
 # Cleanup
 rm -f "$DISK_IMG"
 echo "VM test completed."
