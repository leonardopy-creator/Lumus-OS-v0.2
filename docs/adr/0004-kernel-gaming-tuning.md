 # ADR 0004: Kernel Configuration — Gaming Performance Tuning
 
 ## Status
 Accepted
 
 ## Context
 Need kernel configuration optimized for:
 - Low latency gaming (frame pacing, input latency)
 - High throughput (asset loading, texture streaming)
 - CPU scheduling for game threads
 - Memory management for large textures/assets
 - GPU driver integration (AMD/Intel/NVIDIA)
 
 ## Decision
 Base: Debian 6.11+ kernel with Lumus config:
 - `PREEMPT_DYNAMIC` (default) — flexible preemption
 - `SCHED_EXT` enabled — userspace schedulers (scx_rustland)
 - `HZ=1000` — high resolution timers
 - `TRANSPARENT_HUGEPAGE=madvise` — huge pages on demand
 - ZSWAP/ZRAM with zstd + z3fold — compressed swap in RAM
 - AMD P-State active — collaborative frequency scaling
 - Gaming sysctl tuning (network, scheduler, VM, I/O)
 
 ## Consequences
 ### Positive
 - PREEMPT_DYNAMIC: Best of both worlds — low latency when needed, throughput otherwise
 - SCHED_EXT + scx_rustland: Game-aware scheduling, isolates game threads
 - HZ=1000: 1ms timer resolution for frame pacing
 - ZRAM: Effectively doubles RAM for compressed pages, reduces swap I/O
 - AMD P-State active: Better frequency response than cpufreq
 - Sysctls: Measurable latency reduction in benchmarks
 
 ### Negative
 - SCHED_EXT requires kernel 6.12+ for full features (6.11 has partial)
 - scx_rustland userspace daemon needs Rust toolchain
 - HZ=1000: Slightly more timer interrupts (~1% CPU overhead)
 - Custom kernel: Must rebuild on every Debian kernel update (automated via CI)
 - NVIDIA DKMS: Must rebuild on kernel update (handled by DKMS)
 
 ## Key Config Options
 ```
 CONFIG_PREEMPT_DYNAMIC=y
 CONFIG_SCHED_EXT=y
 CONFIG_HZ=1000
 CONFIG_TRANSPARENT_HUGEPAGE_MADVISE=y
 CONFIG_ZSWAP=y
 CONFIG_ZSWAP_COMPRESSOR_DEFAULT_ZSTD=y
 CONFIG_ZSWAP_ZPOOL_DEFAULT_Z3FOLD=y
 CONFIG_ZRAM=y
 CONFIG_X86_AMD_PSTATE=y
 CONFIG_IOSCHED_BFQ=y
 CONFIG_BFQ_GROUP_IOSCHED=y
 ```
 
 ## Kernel Command Line
 ```
 quiet splash systemd.show_status=0 rd.udev.log_level=3
 nvme_load=YES
 zswap.enabled=1 zswap.compressor=zstd zswap.zpool=z3fold
 transparent_hugepage=madvise
 mitigations=off
 amd_pstate=active
 ```
 
 ## Scheduler: scx_rustland
 - Rust-based userspace scheduler via sched_ext
 - Detects games via cgroups/exe names
 - Assigns game threads to performance cores
 - Isolates background tasks to efficiency cores
 - Fallback: kernel EEVDF if userspace unavailable
 
 ## References
 - sched_ext: https://github.com/sched-ext/scx
 - scx_rustland: https://github.com/sched-ext/rustland
 - AMD P-State: https://www.kernel.org/doc/html/latest/admin-guide/pm/amd-pstate.html
 - ZSWAP: https://www.kernel.org/doc/html/latest/admin-guide/mm/zswap.html
