 #include "SystemService.hpp"
 
 #include <QProcess>
 #include <QFile>
 #include <QDir>
 #include <QRegularExpression>
 #include <QDebug>
 
 SystemService* SystemService::s_instance = nullptr;
 
 SystemService::SystemService(QObject* parent)
     : QObject(parent)
 {
     s_instance = this;
 }
 
 SystemService::~SystemService()
 {
     if (s_instance == this) {
         s_instance = nullptr;
     }
 }
 
 SystemService* SystemService::instance()
 {
     return s_instance;
 }
 
 QVariantMap SystemService::systemInfo() const
 {
     QVariantMap info;
     
     // OS
     QFile osRelease("/etc/os-release");
     if (osRelease.open(QIODevice::ReadOnly)) {
         QString content = QString::fromUtf8(osRelease.readAll());
         QRegularExpression re(R"((\w+)="([^"]*)")");
         auto it = re.globalMatch(content);
         while (it.hasNext()) {
             auto match = it.next();
             info[match.captured(1)] = match.captured(2);
         }
     }
     
     // Kernel
     info["kernel"] = kernelVersion();
     
     // Hostname
     QProcess hostname;
     hostname.start("hostnamectl", {"--static"});
     hostname.waitForFinished();
     info["hostname"] = QString::fromUtf8(hostname.readAllStandardOutput()).trimmed();
     
     // Uptime
     QFile uptimeFile("/proc/uptime");
     if (uptimeFile.open(QIODevice::ReadOnly)) {
         double seconds = QString::fromUtf8(uptimeFile.readAll()).split(' ').first().toDouble();
         int days = seconds / 86400;
         int hours = (seconds - days * 86400) / 3600;
         int mins = (seconds - days * 86400 - hours * 3600) / 60;
         info["uptime"] = QString("%1d %2h %3m").arg(days).arg(hours).arg(mins);
     }
     
     return info;
 }
 
 QVariantMap SystemService::cpuInfo() const
 {
     QVariantMap info;
     
     QFile cpuinfo("/proc/cpuinfo");
     if (cpuinfo.open(QIODevice::ReadOnly)) {
         QString content = QString::fromUtf8(cpuinfo.readAll());
         QRegularExpression re(R"(^(\w+)\s*:\s*(.+)$)", QRegularExpression::MultilineOption);
         auto it = re.globalMatch(content);
         
         QString modelName;
         int cores = 0;
         int threads = 0;
         QString vendor;
         
         while (it.hasNext()) {
             auto match = it.next();
             QString key = match.captured(1);
             QString value = match.captured(2).trimmed();
             
             if (key == "model name" && modelName.isEmpty()) {
                 modelName = value;
             } else if (key == "vendor_id" && vendor.isEmpty()) {
                 vendor = value;
             } else if (key == "processor") {
                 threads++;
             } else if (key == "cpu cores") {
                 cores = value.toInt();
             }
         }
         
         info["model"] = modelName;
         info["vendor"] = vendor;
         info["cores"] = cores > 0 ? cores : (threads / 2);
         info["threads"] = threads;
         
         // Current frequency
         QDir cpufreqDir("/sys/devices/system/cpu/cpu0/cpufreq/");
         if (cpufreqDir.exists()) {
             info["curFreq"] = readFile(cpufreqDir.filePath("scaling_cur_freq")).toLongLong() / 1000; // MHz
             info["maxFreq"] = readFile(cpufreqDir.filePath("cpuinfo_max_freq")).toLongLong() / 1000;
             info["minFreq"] = readFile(cpufreqDir.filePath("cpuinfo_min_freq")).toLongLong() / 1000;
             info["governor"] = readFile(cpufreqDir.filePath("scaling_governor")).trimmed();
             info["driver"] = readFile(cpufreqDir.filePath("scaling_driver")).trimmed();
         }
         
         // Temperature
         QDir thermalDir("/sys/class/thermal/");
         if (thermalDir.exists()) {
             QStringList zones = thermalDir.entryList(QStringList() << "thermal_zone*", QDir::Dirs | QDir::NoDotAndDotDot);
             for (const QString& zone : zones) {
                 QString type = readFile(thermalDir.filePath(zone + "/type")).trimmed();
                 if (type.contains("cpu", Qt::CaseInsensitive) || type.contains("x86", Qt::CaseInsensitive)) {
                     QString temp = readFile(thermalDir.filePath(zone + "/temp")).trimmed();
                     if (!temp.isEmpty()) {
                         info["temperature"] = temp.toLongLong() / 1000; // Celsius
                         break;
                     }
                 }
             }
         }
     }
     
     return info;
 }
 
 QVariantMap SystemService::memoryInfo() const
 {
     QVariantMap info;
     
     QFile meminfo("/proc/meminfo");
     if (meminfo.open(QIODevice::ReadOnly)) {
         QString content = QString::fromUtf8(meminfo.readAll());
         QRegularExpression re(R"(^(\w+):\s+(\d+)\s+(\w+)$)", QRegularExpression::MultilineOption);
         auto it = re.globalMatch(content);
         
         qint64 total = 0, available = 0, free = 0, buffers = 0, cached = 0, swapTotal = 0, swapFree = 0;
         
         while (it.hasNext()) {
             auto match = it.next();
             QString key = match.captured(1);
             qint64 value = match.captured(2).toLongLong();
             QString unit = match.captured(3);
             
             qint64 kb = (unit == "kB") ? value : value * 1024;
             
             if (key == "MemTotal") total = kb;
             else if (key == "MemAvailable") available = kb;
             else if (key == "MemFree") free = kb;
             else if (key == "Buffers") buffers = kb;
             else if (key == "Cached") cached = kb;
             else if (key == "SwapTotal") swapTotal = kb;
             else if (key == "SwapFree") swapFree = kb;
         }
         
         info["total"] = total;
         info["available"] = available;
         info["used"] = total - available;
         info["free"] = free;
         info["buffers"] = buffers;
         info["cached"] = cached;
         info["swapTotal"] = swapTotal;
         info["swapUsed"] = swapTotal - swapFree;
         info["swapFree"] = swapFree;
         info["percentUsed"] = total > 0 ? (double)(total - available) / total * 100.0 : 0.0;
     }
     
     return info;
 }
 
 QVariantMap SystemService::gpuInfo() const
 {
     // Delegate to GpuModel
     return QVariantMap();
 }
 
 QVariantMap SystemService::diskInfo() const
 {
     QVariantMap info;
     
     QProcess df;
     df.start("df", {"-h", "--output=source,size,used,avail,pcent,target", "-x", "tmpfs", "-x", "devtmpfs", "-x", "squashfs"});
     df.waitForFinished();
     
     QString output = QString::fromUtf8(df.readAllStandardOutput());
     QStringList lines = output.split('\n', Qt::SkipEmptyParts);
     
     QVariantList disks;
     for (int i = 1; i < lines.count(); ++i) { // Skip header
         QStringList parts = lines[i].split(' ', Qt::SkipEmptyParts);
         if (parts.count() >= 6) {
             QVariantMap disk;
             disk["device"] = parts[0];
             disk["size"] = parts[1];
             disk["used"] = parts[2];
             disk["avail"] = parts[3];
             disk["usePercent"] = parts[4];
             disk["mountpoint"] = parts[5];
             disks.append(disk);
         }
     }
     
     info["disks"] = disks;
     return info;
 }
 
 QString SystemService::kernelVersion() const
 {
     QProcess uname;
     uname.start("uname", {"-r"});
     uname.waitForFinished();
     return QString::fromUtf8(uname.readAllStandardOutput()).trimmed();
 }
 
 QString SystemService::osVersion() const
 {
     QFile osRelease("/etc/os-release");
     if (osRelease.open(QIODevice::ReadOnly)) {
         QString content = QString::fromUtf8(osRelease.readAll());
         QRegularExpression re(R"(VERSION="([^"]*)")");
         auto match = re.match(content);
         if (match.hasMatch()) return match.captured(1);
     }
     return "Unknown";
 }
 
 bool SystemService::setCpuGovernor(const QString& governor)
 {
     QStringList governors = {"performance", "powersave", "schedutil", "ondemand", "conservative"};
     if (!governors.contains(governor)) return false;
     
     QDir cpuDir("/sys/devices/system/cpu/");
     QStringList cpus = cpuDir.entryList(QStringList() << "cpu[0-9]*", QDir::Dirs | QDir::NoDotAndDotDot);
     
     for (const QString& cpu : cpus) {
         QString govPath = cpuDir.filePath(cpu + "/cpufreq/scaling_governor");
         QFile file(govPath);
         if (file.open(QIODevice::WriteOnly)) {
             file.write(governor.toUtf8());
             file.close();
         } else {
             return false;
         }
     }
     return true;
 }
 
 QString SystemService::currentCpuGovernor() const
 {
     return readFile("/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor").trimmed();
 }
 
 bool SystemService::enableService(const QString& service)
 {
     QProcess process;
     process.start("pkexec", {"systemctl", "enable", "--now", service});
     process.waitForFinished(-1);
     return process.exitCode() == 0;
 }
 
 bool SystemService::disableService(const QString& service)
 {
     QProcess process;
     process.start("pkexec", {"systemctl", "disable", "--now", service});
     process.waitForFinished(-1);
     return process.exitCode() == 0;
 }
 
 bool SystemService::restartService(const QString& service)
 {
     QProcess process;
     process.start("pkexec", {"systemctl", "restart", service});
     process.waitForFinished(-1);
     return process.exitCode() == 0;
 }
 
 QString SystemService::serviceStatus(const QString& service) const
 {
     QProcess process;
     process.start("systemctl", {"is-active", service});
     process.waitForFinished();
     return QString::fromUtf8(process.readAllStandardOutput()).trimmed();
 }
 
 bool SystemService::applySysctl(const QString& key, const QString& value)
 {
     QProcess process;
     process.start("pkexec", {"sysctl", "-w", key + "=" + value});
     process.waitForFinished(-1);
     
     if (process.exitCode() == 0) {
         // Persist to /etc/sysctl.d/99-lumus-runtime.conf
         QProcess::execute("pkexec", {"bash", "-c", "echo '" + key + "=" + value + "' >> /etc/sysctl.d/99-lumus-runtime.conf"});
         return true;
     }
     return false;
 }
 
 QString SystemService::readSysctl(const QString& key) const
 {
     QProcess process;
     process.start("sysctl", {"-n", key});
     process.waitForFinished();
     return QString::fromUtf8(process.readAllStandardOutput()).trimmed();
 }
 
 QString SystemService::readFile(const QString& path) const
 {
     QFile file(path);
     if (file.open(QIODevice::ReadOnly)) {
         return QString::fromUtf8(file.readAll()).trimmed();
     }
     return QString();
 }
