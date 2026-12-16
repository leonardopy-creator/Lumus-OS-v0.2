 #include "GpuModel.hpp"
 
 #include <QProcess>
 #include <QRegularExpression>
 #include <QDebug>
 #include <QStandardPaths>
 
 GpuModel* GpuModel::s_instance = nullptr;
 
 GpuModel::GpuModel(QObject* parent)
     : QObject(parent)
 {
     s_instance = this;
     detectGpus();
 }
 
 GpuModel::~GpuModel()
 {
     if (s_instance == this) {
         s_instance = nullptr;
     }
 }
 
 GpuModel* GpuModel::instance()
 {
     return s_instance;
 }
 
 void GpuModel::refresh()
 {
     detectGpus();
     emit gpusChanged();
 }
 
 QVariantList GpuModel::gpus() const
 {
     QVariantList list;
     for (const auto& gpu : m_gpus) {
         QVariantMap map;
         map["vendor"] = gpu.vendor;
         map["name"] = gpu.name;
         map["driver"] = gpu.driver;
         map["recommendedDriver"] = gpu.recommendedDriver;
         map["isActive"] = gpu.isActive;
         map["pciId"] = gpu.pciId;
         map["temperature"] = gpu.temperature;
         map["memoryUsed"] = gpu.memoryUsed;
         map["memoryTotal"] = gpu.memoryTotal;
         list.append(map);
     }
     return list;
 }
 
 QString GpuModel::recommendedDriverForVendor(const QString& vendor) const
 {
     if (vendor == "nvidia") return "nvidia-driver (proprietary)";
     if (vendor == "amd") return "mesa (open source)";
     if (vendor == "intel") return "mesa (open source)";
     return "unknown";
 }
 
 bool GpuModel::installDriver(const QString& vendor)
 {
     emit driverInstallationStarted(vendor);
     
     QStringList packages;
     if (vendor == "nvidia") {
         packages = {"nvidia-dkms", "nvidia-driver", "nvidia-settings", "nvidia-cuda-toolkit"};
     } else if (vendor == "amd") {
         packages = {"firmware-amd-graphics", "mesa-va-drivers", "mesa-vdpau-drivers"};
     } else if (vendor == "intel") {
         packages = {"intel-media-va-driver", "intel-gpu-tools", "firmware-intel-graphics"};
     } else {
         emit driverInstallationFinished(vendor, false, "Unknown vendor");
         return false;
     }
     
     // Run apt install via pkexec
     QStringList args = {"apt", "install", "-y"};
     args.append(packages);
     
     QProcess process;
     process.start("pkexec", args);
     process.waitForFinished(-1);
     
     bool success = (process.exitCode() == 0);
     QString message = success ? "Driver installed successfully" : 
         QString::fromUtf8(process.readAllStandardError());
     
     if (success) {
         // Update initramfs and bootloader
         QProcess::execute("pkexec", {"update-initramfs", "-u"});
         QProcess::execute("pkexec", {"bootctl", "update"});
     }
     
     emit driverInstallationFinished(vendor, success, message);
     refresh();
     return success;
 }
 
 bool GpuModel::removeDriver(const QString& vendor)
 {
     emit driverInstallationStarted(vendor);
     
     QStringList packages;
     if (vendor == "nvidia") {
         packages = {"nvidia-dkms", "nvidia-driver", "nvidia-settings", "nvidia-cuda-toolkit"};
     } else if (vendor == "amd") {
         packages = {"firmware-amd-graphics", "mesa-va-drivers", "mesa-vdpau-drivers"};
     } else if (vendor == "intel") {
         packages = {"intel-media-va-driver", "intel-gpu-tools", "firmware-intel-graphics"};
     } else {
         emit driverInstallationFinished(vendor, false, "Unknown vendor");
         return false;
     }
     
     QStringList args = {"apt", "remove", "--purge", "-y"};
     args.append(packages);
     args.append({"autoremove", "-y"});
     
     QProcess process;
     process.start("pkexec", args);
     process.waitForFinished(-1);
     
     bool success = (process.exitCode() == 0);
     QString message = success ? "Driver removed successfully" : 
         QString::fromUtf8(process.readAllStandardError());
     
     if (success) {
         QProcess::execute("pkexec", {"update-initramfs", "-u"});
         QProcess::execute("pkexec", {"bootctl", "update"});
     }
     
     emit driverInstallationFinished(vendor, success, message);
     refresh();
     return success;
 }
 
 void GpuModel::detectGpus()
 {
     m_gpus.clear();
     
     QProcess lspci;
     lspci.start("lspci", {"-nn", "-v"});
     lspci.waitForFinished();
     
     QString output = QString::fromUtf8(lspci.readAllStandardOutput());
     QStringList lines = output.split('\n', Qt::SkipEmptyParts);
     
     GpuInfo currentGpu;
     bool inGpuSection = false;
     
     for (const QString& line : lines) {
         // New device section
         if (line.contains(QRegularExpression(R"(^\S+\s+VGA|^\S+\s+3D|^\S+\s+Display)"))) {
             if (inGpuSection && !currentGpu.name.isEmpty()) {
                 m_gpus.append(currentGpu);
             }
             currentGpu = GpuInfo();
             inGpuSection = true;
             
             // Extract PCI ID and name
             QRegularExpression re(R"(^(\S+)\s+(?:VGA|3D|Display)\s+controller[:\s]+\[([^\]]+)\]\s+(.+))");
             auto match = re.match(line);
             if (match.hasMatch()) {
                 currentGpu.pciId = match.captured(1);
                 QString vendorId = match.captured(2);
                 currentGpu.name = match.captured(3).trimmed();
                 
                 // Determine vendor from PCI ID
                 if (vendorId.startsWith("10de:")) currentGpu.vendor = "nvidia";
                 else if (vendorId.startsWith("1002:") || vendorId.startsWith("1022:")) currentGpu.vendor = "amd";
                 else if (vendorId.startsWith("8086:")) currentGpu.vendor = "intel";
                 else currentGpu.vendor = "unknown";
             }
         }
         // Driver in use
         else if (inGpuSection && line.contains("Kernel driver in use:")) {
             currentGpu.driver = line.split(":").last().trimmed();
         }
         // Kernel modules
         else if (inGpuSection && line.contains("Kernel modules:")) {
             QString modules = line.split(":").last().trimmed();
             if (currentGpu.driver.isEmpty()) {
                 currentGpu.driver = modules.split(",").first().trimmed();
             }
         }
     }
     
     // Don't forget the last GPU
     if (inGpuSection && !currentGpu.name.isEmpty()) {
         m_gpus.append(currentGpu);
     }
     
     // Determine recommended drivers and active status
     for (auto& gpu : m_gpus) {
         if (gpu.vendor == "nvidia") {
             gpu.recommendedDriver = "nvidia-driver (proprietary)";
             gpu.isActive = (gpu.driver == "nvidia");
         } else if (gpu.vendor == "amd") {
             gpu.recommendedDriver = "mesa (open source)";
             gpu.isActive = (gpu.driver == "amdgpu");
         } else if (gpu.vendor == "intel") {
             gpu.recommendedDriver = "mesa (open source)";
             gpu.isActive = (gpu.driver == "i915");
         }
     }
     
     updateGpuFlags();
 }
 
 void GpuModel::updateGpuFlags()
 {
     m_hasNvidia = false;
     m_hasAmd = false;
     m_hasIntel = false;
     
     for (const auto& gpu : m_gpus) {
         if (gpu.vendor == "nvidia") m_hasNvidia = true;
         else if (gpu.vendor == "amd") m_hasAmd = true;
         else if (gpu.vendor == "intel") m_hasIntel = true;
     }
 }
