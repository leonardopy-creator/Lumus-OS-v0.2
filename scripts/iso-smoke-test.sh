 #!/bin/bash
 # Lumus OS - ISO Smoke Test
 # Quick automated test of ISO boot
 
 set -euo pipefail
 
 ISO_PATH="${1:-}"
 TIMEOUT="${2:-120}"
 
 if [ -z "$ISO_PATH" ] || [ ! -f "$ISO_PATH" ]; then
     echo "Usage: $0 <path-to-iso> [timeout-seconds]"
     exit 1
 fi
 
 echo "=== Lumus OS ISO Smoke Test ==="
 echo "ISO: $ISO_PATH"
 echo "Timeout: ${TIMEOUT}s"
 
 # Create expect script for automated interaction
 cat > /tmp/smoke-test.exp <<'EOF'
 spawn qemu-system-x86_64 \
     -enable-kvm \
     -m 2G \
     -cpu host \
     -smp 2 \
     -machine q35,accel=kvm \
     -bios /usr/share/OVMF/OVMF_CODE_4M.fd \
     -cdrom $env(ISO_PATH) \
     -boot d \
     -nographic \
     -serial stdio \
     -device virtio-net-pci,netdev=net0 \
     -netdev user,id=net0 \
     -device virtio-gpu-pci \
     -monitor none
 
 set timeout $env(TIMEOUT)
 
 # Wait for bootloader
 expect {
     "systemd-boot" { send "\r" }
     "GRUB" { send "\r" }
     timeout { exit 1 }
 }
 
 # Wait for live system to boot
 expect {
     "lumus login:" { 
         send "live\r"
         expect "Password:"
         send "\r"
     }
     "Welcome to Lumus OS" { exit 0 }
     timeout { exit 1 }
 }
 
 # Test basic commands
 expect "live@lumus:~$"
 send "uname -r\r"
 expect "live@lumus:~$"
 send "lsblk\r"
 expect "live@lumus:~$"
 send "systemctl status NetworkManager\r"
 expect "live@lumus:~$"
 send "flatpak list\r"
 expect "live@lumus:~$"
 
 # Success
 puts "\n=== SMOKE TEST PASSED ==="
 exit 0
 EOF
 
 export ISO_PATH TIMEOUT
 if command -v expect >/dev/null 2>&1; then
     expect /tmp/smoke-test.exp
     RESULT=$?
 else
     echo "expect not installed, running manual test..."
     timeout "$TIMEOUT" qemu-system-x86_64 \
         -enable-kvm -m 2G -cpu host -smp 2 \
         -machine q35,accel=kvm \
         -bios /usr/share/OVMF/OVMF_CODE_4M.fd \
         -cdrom "$ISO_PATH" \
         -boot d -nographic -serial stdio \
         -device virtio-net-pci,netdev=net0 \
         -netdev user,id=net0 \
         -device virtio-gpu-pci
     RESULT=$?
 fi
 
 rm -f /tmp/smoke-test.exp
 
 if [ $RESULT -eq 0 ]; then
     echo "=== SMOKE TEST PASSED ==="
 else
     echo "=== SMOKE TEST FAILED (exit code: $RESULT) ==="
     exit 1
 fi
