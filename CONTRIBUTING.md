 # Contributing to Lumus OS
 
 Thank you for your interest in contributing to Lumus OS! This document outlines
 the process for contributing code, documentation, designs, and more.
 
 ## Code of Conduct
 
 By participating in this project, you agree to abide by our [Code of Conduct](CODE_OF_CONDUCT.md).
 Please read it before contributing.
 
 ## Ways to Contribute
 
 - **Code**: Kernel config, live-build hooks, Calamares modules, lumus-settings app
 - **Design**: Theme improvements, icons, wallpapers, UI/UX suggestions
 - **Documentation**: Wiki, ADRs, installation guides, troubleshooting
 - **Testing**: ISO testing on hardware, VM testing, gaming benchmarks
 - **Packaging**: Debian packaging, Flatpak manifests, OBS/GitHub Actions
 - **Translation**: Localize lumus-settings, installer, documentation
 
 ## Development Workflow
 
 1. **Fork** the repository on GitHub
 2. **Create a branch** for your change: `git checkout -b feature/amazing-feature`
 3. **Make your changes** following the coding standards below
 4. **Test** your changes (build ISO, run in VM, test on hardware)
 5. **Commit** with clear messages following Conventional Commits
 6. **Push** to your fork
 7. **Open a Pull Request** against `main`
 
 ## Coding Standards
 
 ### Shell Scripts (live-build, hooks, scripts)
 - ShellCheck clean: `shellcheck script.sh`
 - Use `set -euo pipefail`
 - POSIX-compatible where possible
 - Functions for repeated logic
 - Descriptive variable names
 
 ### Python (Calamares modules)
 - Black formatted: `black module.py`
 - Type hints where practical
 - Docstrings for public functions
 - Logging via Calamares utils
 
 ### C++/Qt (lumus-settings)
 - clang-format (LLVM style)
 - C++20 standard
 - Qt6/KF6 best practices
 - Model/View separation
 - Singleton services via QML_SINGLETON
 
 ### QML (lumus-settings UI)
 - 4-space indentation
 - Kirigami components preferred
 - Semantic color roles from palette
 - Responsive layouts (Layout.fillWidth, etc.)
 - i18n() for all user-visible strings
 
 ### Debian Packaging
 - debhelper compat 13
 - Standards-Version current
 - Lintian clean: `lintian package.deb`
 - Proper dependencies (Depends, Recommends, Suggests)
 - Changelog entries for each upload
 
 ### Git Commits (Conventional Commits)
 ```
 <type>(<scope>): <description>
 
 [optional body]
 
 [optional footer]
 ```
 
 Types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `chore`, `build`, `ci`
 
 Examples:
 - `feat(kernel): add SCHED_EXT support for scx_rustland`
 - `fix(live-build): correct btrfs subvolume mount options`
 - `docs(adr): add ADR for graphics stack decision`
 - `chore(deps): update Mesa to 24.3 in package list`
 
 ## Building and Testing
 
 ### Prerequisites
 - Debian/Ubuntu host (or VM) with KVM
 - `live-build`, `debootstrap`, `qemu-system-x86`, `docker`
 - For kernel: `build-essential`, `libncurses-dev`, `bison`, `flex`, `libssl-dev`, `libelf-dev`, `bc`, `dwarves`, `zstd`, `pahole`
 - For lumus-settings: `qt6-base-dev`, `qt6-declarative-dev`, `libkf6kirigami2-dev`, `cmake`, `extra-cmake-modules`
 
 ### Quick Test Cycle
 ```bash
 # 1. Make changes
 # 2. Build kernel (if kernel config changed)
 make kernel
 
 # 3. Build settings app (if C++/QML changed)
 make settings
 
 # 4. Copy theme assets
 make theme
 
 # 5. Build ISO (requires sudo)
 make iso
 
 # 6. Test in VM
 make test
 ```
 
 ### CI Pipeline
 All PRs run:
 - Kernel build in Docker
 - ISO build in privileged Docker with KVM
 - Linting (shellcheck, black, clang-format, lintian)
 - Smoke test of generated ISO
 
 ## Reporting Issues
 
 Use GitHub Issues with the appropriate template:
 - **Bug Report**: Something doesn't work
 - **Feature Request**: New functionality
 - **Documentation**: Missing or incorrect docs
 - **Hardware Report**: Compatibility issues on specific hardware
 
 Include:
 - Lumus OS version (ISO date/build)
 - Hardware specs (CPU, GPU, RAM, storage)
 - Steps to reproduce
 - Expected vs actual behavior
 - Logs (`journalctl`, `dmesg`, `/var/log/calamares.log`)
 
 ## Hardware Testing
 
 We especially need testing on:
 - AMD GPUs (RDNA 1/2/3)
 - NVIDIA GPUs (Turing, Ampere, Ada)
 - Intel GPUs (Xe, Arc)
 - Laptops (Optimus, switchable graphics)
 - Handhelds (Steam Deck, ROG Ally, Legion Go)
 - Secure Boot enabled/disabled
 - Dual-boot with Windows
 
 ## Review Process
 
 1. Automated checks must pass
 2. At least one maintainer review
 3. No unresolved conversations
 4. Linear history (rebase, don't merge)
 5. Squash commits if needed
 
 ## Release Process
 
 1. Version bump in `CMakeLists.txt`, `debian/changelog`, `kernel/build.sh`
 2. Update CHANGELOG.md
 3. Tag release: `git tag -a v1.0.0 -m "Lumus OS 1.0 (lumen)"`
 4. GitHub Actions builds and publishes ISO + packages
 6. Create GitHub Release with artifacts
 7. Announce on discussions/social
 
 ## Questions?
 
 - GitHub Discussions: https://github.com/lumus-os/lumus-os/discussions
 - Discord: (link when available)
 - Matrix: (link when available)
 
 ---
 *This document is a living document. Feel free to propose improvements via PR.*
