 #!/usr/bin/env python3
 # Lumus OS - Post-Install Module for Calamares
 # Final system configuration after installation
 
 import subprocess
 import logging
 import os
 
 from utils import install_packages, run_command, target_env_call
 
 logger = logging.getLogger(__name__)
 
 def run_module(module, config):
     """Main entry point for Calamares module."""
     logger.info("Starting Lumus Post-Install module")
     
     # Enable essential services
     services = [
         "NetworkManager",
         "bluetooth",
         "tlp",
         "thermald",
         "fstrim.timer",
         "btrfsmaintenance-refresh.path",
         "snapper-timeline.timer",
         "snapper-cleanup.timer",
         "systemd-oomd",
         "systemd-timesyncd",
         "systemd-resolved",
         "systemd-homed",  # optional, for portable home dirs
     ]
     
     for service in services:
         try:
             target_env_call(["systemctl", "enable", service])
             logger.info(f"Enabled service: {service}")
         except Exception as e:
             logger.warning(f"Failed to enable {service}: {e}")
     
     # Disable unwanted services
     unwanted = [
         "apt-daily.timer",
         "apt-daily-upgrade.timer",
         "man-db.timer",
         "motd-news.timer",
     ]
     
     for service in unwanted:
         try:
             target_env_call(["systemctl", "disable", service])
             logger.info(f"Disabled service: {service}")
         except Exception as e:
             logger.debug(f"Service {service} not found or already disabled: {e}")
     
     # Configure Flatpak for all users
     try:
         target_env_call(["flatpak", "remote-add", "--if-not-exists", "--system", 
                          "flathub", "https://flathub.org/repo/flathub.flatpakrepo"])
         logger.info("System-wide Flathub configured")
     except Exception as e:
         logger.warning(f"System Flatpak config failed: {e}")
     
     # Set up zram-generator
     try:
         target_env_call(["systemctl", "enable", "systemd-zram-setup@zram0.service"])
         logger.info("ZRAM generator enabled")
     except Exception as e:
         logger.warning(f"ZRAM enable failed: {e}")
     
     # Configure gamemoded
     try:
         target_env_call(["systemctl", "enable", "--global", "gamemoded"])
         logger.info("Gamemode user service enabled")
     except Exception as e:
         logger.warning(f"Gamemode enable failed: {e}")
     
     # Configure firewalld/ufw
     try:
         target_env_call(["ufw", "enable"])
         target_env_call(["ufw", "default", "deny", "incoming"])
         target_env_call(["ufw", "default", "allow", "outgoing"])
         # Allow gaming ports
         target_env_call(["ufw", "allow", "27000:27100/udp"])  # Steam
         target_env_call(["ufw", "allow", "27000:27100/tcp"])
         target_env_call(["ufw", "allow", "3478/udp"])  # STUN
         target_env_call(["ufw", "allow", "3478/tcp"])
         logger.info("Firewall configured for gaming")
     except Exception as e:
         logger.warning(f"Firewall config failed: {e}")
     
     # Set up automatic updates (unattended-upgrades)
     try:
         install_packages(["unattended-upgrades", "apt-listchanges"])
         target_env_call(["dpkg-reconfigure", "-f", "noninteractive", "unattended-upgrades"])
         # Configure for security only
         target_env_call(["bash", "-c", "echo 'Unattended-Upgrade::Allowed-Origins { \"${distro_id}:${distro_codename}-security\"; };' > /etc/apt/apt.conf.d/51-lumus-unattended"])
         target_env_call(["bash", "-c", "echo 'Unattended-Upgrade::AutoFixInterruptedDpkg \"true\";' >> /etc/apt/apt.conf.d/51-lumus-unattended"])
         target_env_call(["bash", "-c", "echo 'Unattended-Upgrade::MinimalSteps \"true\";' >> /etc/apt/apt.conf.d/51-lumus-unattended"])
         target_env_call(["bash", "-c", "echo 'Unattended-Upgrade::Remove-Unused-Dependencies \"true\";' >> /etc/apt/apt.conf.d/51-lumus-unattended"])
         target_env_call(["bash", "-c", "echo 'Unattended-Upgrade::Automatic-Reboot \"false\";' >> /etc/apt/apt.conf.d/51-lumus-unattended"])
         logger.info("Unattended upgrades configured (security only)")
     except Exception as e:
         logger.warning(f"Unattended upgrades config failed: {e}")
     
     # Configure snapper for root and home
     try:
         # Ensure snapper configs exist (created by package)
         target_env_call(["snapper", "-c", "root", "create-config", "/"])
         target_env_call(["snapper", "-c", "home", "create-config", "/home"])
         # Set timeline limits
         target_env_call(["snapper", "-c", "root", "set-config", "TIMELINE_LIMIT_HOURLY=10", "TIMELINE_LIMIT_DAILY=10", "TIMELINE_LIMIT_WEEKLY=4", "TIMELINE_LIMIT_MONTHLY=4"])
         target_env_call(["snapper", "-c", "home", "set-config", "TIMELINE_LIMIT_HOURLY=10", "TIMELINE_LIMIT_DAILY=10", "TIMELINE_LIMIT_WEEKLY=4", "TIMELINE_LIMIT_MONTHLY=4"])
         logger.info("Snapper configured")
     except Exception as e:
         logger.warning(f"Snapper config failed: {e}")
     
     # Generate initramfs with all modules
     try:
         target_env_call(["update-initramfs", "-u", "-k", "all"])
         logger.info("Initramfs regenerated")
     except Exception as e:
         logger.warning(f"Initramfs regeneration failed: {e}")
     
     # Update GRUB/systemd-boot
     try:
         target_env_call(["bootctl", "update"])
         logger.info("systemd-boot updated")
     except Exception as e:
         logger.warning(f"Bootloader update failed: {e}")
     
     # Create initial snapshots
     try:
         target_env_call(["snapper", "-c", "root", "create", "--description", "Post-installation snapshot", "--type", "single"])
         target_env_call(["snapper", "-c", "home", "create", "--description", "Post-installation snapshot", "--type", "single"])
         logger.info("Initial snapshots created")
     except Exception as e:
         logger.warning(f"Initial snapshot creation failed: {e}")
     
     # Set hostname
     try:
         target_env_call(["hostnamectl", "set-hostname", "lumus"])
         logger.info("Hostname set to 'lumus'")
     except Exception as e:
         logger.warning(f"Hostname set failed: {e}")
     
     # Configure sudo for wheel group
     try:
         target_env_call(["bash", "-c", "echo '%wheel ALL=(ALL:ALL) ALL' > /etc/sudoers.d/99-wheel"])
         target_env_call(["chmod", "440", "/etc/sudoers.d/99-wheel"])
         logger.info("Wheel group sudo configured")
     except Exception as e:
         logger.warning(f"Sudo config failed: {e}")
     
     # Configure AppArmor
     try:
         target_env_call(["systemctl", "enable", "apparmor"])
         logger.info("AppArmor enabled")
     except Exception as e:
         logger.warning(f"AppArmor enable failed: {e}")
     
     logger.info("Lumus Post-Install module completed")
     return None
 
 def pretty_name():
     return "Lumus Post-Install Configuration"
