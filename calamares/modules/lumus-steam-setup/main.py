 #!/usr/bin/env python3
 # Lumus OS - Steam Setup Module for Calamares
 # Configures Flatpak, installs Steam, Proton-GE, Heroic, Lutris, Bottles
 
 import subprocess
 import logging
 import os
 
 from utils import install_packages, run_command, target_env_call
 
 logger = logging.getLogger(__name__)
 
 def run_module(module, config):
     """Main entry point for Calamares module."""
     logger.info("Starting Lumus Steam Setup module")
     
     # Ensure Flatpak is installed
     try:
         install_packages(["flatpak", "flatpak-xdg-utils"])
         logger.info("Flatpak installed")
     except Exception as e:
         logger.error(f"Failed to install Flatpak: {e}")
         return ("steam_setup_failed", f"Failed to install Flatpak: {e}")
     
     # Add Flathub remote
     try:
         target_env_call(["flatpak", "remote-add", "--if-not-exists", "flathub", 
                          "https://flathub.org/repo/flathub.flatpakrepo"])
         logger.info("Flathub remote added")
     except Exception as e:
         logger.warning(f"Flathub remote add failed: {e}")
     
     # Install Steam (Flatpak)
     if config.get("installFlatpak", True):
         try:
             target_env_call(["flatpak", "install", "-y", "--noninteractive", "flathub", "com.valvesoftware.Steam"])
             logger.info("Steam (Flatpak) installed")
         except Exception as e:
             logger.warning(f"Steam install failed: {e}")
     
     # Install Proton-GE via flatpak (Steam Compatibility Tool)
     if config.get("installProtonGE", True):
         try:
             target_env_call(["flatpak", "install", "-y", "--noninteractive", "flathub", "com.valvesoftware.SteamCompatibilityTool.ProtonGE"])
             logger.info("Proton-GE installed")
         except Exception as e:
             logger.warning(f"Proton-GE install failed: {e}")
     
     # Install Heroic Games Launcher
     if config.get("installHeroic", True):
         try:
             target_env_call(["flatpak", "install", "-y", "--noninteractive", "flathub", "com.heroicgameslauncher.hgl"])
             logger.info("Heroic Games Launcher installed")
         except Exception as e:
             logger.warning(f"Heroic install failed: {e}")
     
     # Install Lutris
     if config.get("installLutris", True):
         try:
             # Lutris is in Debian repos
             install_packages(["lutris"])
             logger.info("Lutris installed")
         except Exception as e:
             logger.warning(f"Lutris install failed: {e}")
     
     # Install Bottles
     if config.get("installBottles", True):
         try:
             target_env_call(["flatpak", "install", "-y", "--noninteractive", "flathub", "com.usebottles.bottles"])
             logger.info("Bottles installed")
         except Exception as e:
             logger.warning(f"Bottles install failed: {e}")
     
     # Configure Flatpak permissions for gaming
     try:
         # Allow Steam access to /run/udev for controller support
         target_env_call(["flatpak", "override", "--filesystem=/run/udev:ro", "com.valvesoftware.Steam"])
         # Allow Lutris access to system
         target_env_call(["flatpak", "override", "--filesystem=host", "com.usebottles.bottles"])
         logger.info("Flatpak permissions configured")
     except Exception as e:
         logger.warning(f"Flatpak permission config failed: {e}")
     
     # Create desktop entries for easy access
     try:
         # Ensure desktop directory exists
         target_env_call(["mkdir", "-p", "/etc/skel/Desktop"])
         target_env_call(["mkdir", "-p", "/etc/skel/.local/share/applications"])
         logger.info("Desktop directories created")
     except Exception as e:
         logger.warning(f"Desktop directory creation failed: {e}")
     
     return None
 
 def pretty_name():
     return "Lumus Steam Setup"
