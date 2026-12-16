 #!/usr/bin/env python3
 # Lumus OS - GPU Drivers Module for Calamares
 # Detects GPU hardware and installs appropriate drivers
 
 import subprocess
 import logging
 import os
 import sys
 
 from utils import install_packages, run_command, target_env_call
 
 logger = logging.getLogger(__name__)
 
 def detect_gpu():
     """Detect GPU vendor(s) present in the system."""
     gpus = {"nvidia": False, "amd": False, "intel": False}
     
     try:
         # Use lspci to detect GPUs
         result = run_command(["lspci", "-nn"])
         output = result.stdout.lower()
         
         if "nvidia" in output or "10de:" in output:
             gpus["nvidia"] = True
             logger.info("NVIDIA GPU detected")
         
         if "amd" in output or "ati" in output or "1002:" in output:
             gpus["amd"] = True
             logger.info("AMD GPU detected")
         
         if "intel" in output and ("vga" in output or "display" in output or "8086:" in output):
             gpus["intel"] = True
             logger.info("Intel GPU detected")
             
     except Exception as e:
         logger.error(f"GPU detection failed: {e}")
     
     return gpus
 
 def get_packages_for_gpu(gpus, config):
     """Determine packages to install based on detected GPUs and config."""
     packages = []
     
     # Always install Mesa/Vulkan base
     packages.extend([
         "mesa-vulkan-drivers",
         "mesa-opencl-icd",
         "libvulkan1",
         "vulkan-tools",
         "vulkan-validationlayers",
     ])
     
     # AMD
     if gpus["amd"] and config.get("installAmd", True):
         packages.extend([
             "firmware-amd-graphics",
             "libdrm-amdgpu1",
             "mesa-va-drivers",
             "mesa-vdpau-drivers",
         ])
     
     # Intel
     if gpus["intel"] and config.get("installIntel", True):
         packages.extend([
             "intel-media-va-driver",
             "intel-gpu-tools",
             "firmware-intel-graphics",
         ])
     
     # NVIDIA (proprietary via DKMS)
     if gpus["nvidia"] and config.get("installNvidia", True):
         packages.extend([
             "nvidia-dkms",
             "nvidia-driver",
             "nvidia-settings",
             "nvidia-xconfig",
             "nvidia-modprobe",
             "nvidia-persistenced",
             "nvidia-cuda-toolkit",
             "nvidia-cuda-dev",
         ])
     
     return packages
 
 def run_module(module, config):
     """Main entry point for Calamares module."""
     logger.info("Starting Lumus GPU Drivers module")
     
     # Detect GPUs
     gpus = detect_gpu()
     
     # Get packages to install
     packages = get_packages_for_gpu(gpus, config)
     
     if not packages:
         logger.info("No GPU packages to install")
         return None
     
     logger.info(f"Installing GPU packages: {packages}")
     
     # Install packages in target system
     try:
         install_packages(packages)
         logger.info("GPU drivers installed successfully")
     except Exception as e:
         logger.error(f"Failed to install GPU packages: {e}")
         return ("gpu_drivers_failed", f"Failed to install GPU drivers: {e}")
     
     # Configure NVIDIA if present
     if gpus["nvidia"]:
         try:
             # Enable nvidia-persistenced
             target_env_call(["systemctl", "enable", "nvidia-persistenced"])
             # Generate modprobe config
             target_env_call(["bash", "-c", "echo 'options nvidia_drm modeset=1' > /etc/modprobe.d/nvidia-drm.conf"])
             target_env_call(["update-initramfs", "-u"])
             logger.info("NVIDIA configuration completed")
         except Exception as e:
             logger.warning(f"NVIDIA post-install config failed: {e}")
     
     return None
 
 def pretty_name():
     return "Lumus GPU Drivers"
