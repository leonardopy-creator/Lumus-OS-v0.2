 #include "KernelModel.hpp"
 
 #include <QProcess>
 #include <QRegularExpression>
 #include <QFileInfo>
 #include <QDir>
 #include <QDebug>
 
 KernelModel* KernelModel::s_instance = nullptr;
 
 KernelModel::KernelModel(QObject* parent)
     : QObject(parent)
 {
     s_instance = this;
     refresh();
 }
 
 KernelModel::~KernelModel()
 {
     if (s_instance == this) {
         s_instance = nullptr;
     }
 }
 
 KernelModel* KernelModel::instance()
 {
     return s_instance;
 }
 
 void KernelModel::refresh()
 {
     detectKernels();
     emit kernelsChanged();
 }
 
 QVariantList KernelModel::kernels() const
 {
     QVariantList list;
     for (const auto& kernel : m_kernels) {
         QVariantMap map;
         map["version"] = kernel.version;
         map["flavor"] = kernel.flavor;
         map["isRunning"] = kernel.isRunning;
         map["isInstalled"] = kernel.isInstalled;
         map["installDate"] = kernel.installDate;
         map["description"] = kernel.description;
         list.append(map);
     }
     return list;
 }
 
 QString KernelModel::runningKernel() const
 {
     return m_runningKernel;
 }
 
 QString KernelModel::recommendedKernel() const
 {
     for (const auto& kernel : m_kernels) {
         if (kernel.flavor == "lumus" && kernel.isInstalled) {
             return kernel.version;
         }
     }
     return m_runningKernel;
 }
 
 bool KernelModel::installKernel(const QString& version)
 {
     emit operationStarted("install");
     
     QStringList args = {"apt", "install", "-y", "linux-image-" + version + "-lumus", "linux-headers-" + version + "-lumus"};
     QProcess process;
     process.start("pkexec", args);
     process.waitForFinished(-1);
     
     bool success = (process.exitCode() == 0);
     QString message = success ? "Kernel installed successfully" : 
         QString::fromUtf8(process.readAllStandardError());
     
     if (success) refresh();
     emit operationFinished("install", success, message);
     return success;
 }
 
 bool KernelModel::removeKernel(const QString& version)
 {
     emit operationStarted("remove");
     
     // Don't remove running kernel
     if (version == m_runningKernel) {
         emit operationFinished("remove", false, "Cannot remove running kernel");
         return false;
     }
     
     QStringList args = {"apt", "remove", "--purge", "-y", "linux-image-" + version + "-lumus", "linux-headers-" + version + "-lumus"};
     QProcess process;
     process.start("pkexec", args);
     process.waitForFinished(-1);
     
     bool success = (process.exitCode() == 0);
     QString message = success ? "Kernel removed successfully" : 
         QString::fromUtf8(process.readAllStandardError());
     
     if (success) refresh();
     emit operationFinished("remove", success, message);
     return success;
 }
 
 bool KernelModel::setDefaultKernel(const QString& version)
 {
     emit operationStarted("set-default");
     
     // Update kernel-install / systemd-boot
     QStringList args = {"kernel-install", "add", version, "/boot/vmlinuz-" + version + "-lumus"};
     QProcess process;
     process.start("pkexec", args);
     process.waitForFinished(-1);
     
     if (process.exitCode() == 0) {
         // Update bootloader
         QProcess::execute("pkexec", {"bootctl", "update"});
         refresh();
         emit operationFinished("set-default", true, "Default kernel updated");
         return true;
     }
     
     QString message = QString::fromUtf8(process.readAllStandardError());
     emit operationFinished("set-default", false, message);
     return false;
 }
 
 void KernelModel::detectKernels()
 {
     m_kernels.clear();
     
     // Get running kernel
     QProcess uname;
     uname.start("uname", {"-r"});
     uname.waitForFinished();
     m_runningKernel = QString::fromUtf8(uname.readAllStandardOutput()).trimmed();
     
     // List installed kernels from /boot
     QDir bootDir("/boot");
     QStringList vmlinuzFiles = bootDir.entryList(QStringList() << "vmlinuz-*", QDir::Files);
     
     for (const QString& file : vmlinuzFiles) {
         // Parse version from filename
         // vmlinuz-6.11.0-1-lumus-amd64
         QString version = file.mid(8); // Remove "vmlinuz-"
         
         KernelInfo info;
         info.version = version;
         info.isRunning = (version == m_runningKernel);
         info.isInstalled = true;
         
         if (version.contains("lumus")) {
             info.flavor = "lumus";
             info.description = "Lumus OS Gaming Kernel";
         } else if (version.contains("lts")) {
             info.flavor = "lts";
             info.description = "Long Term Support Kernel";
         } else {
             info.flavor = "debian";
             info.description = "Debian Stock Kernel";
         }
         
         // Get install date from package
         QProcess dpkg;
         dpkg.start("dpkg-query", {"-W", "-f", "${Installed-Time}\\n", "linux-image-" + version});
         dpkg.waitForFinished();
         QString dateStr = QString::fromUtf8(dpkg.readAllStandardOutput()).trimmed();
         if (!dateStr.isEmpty() && dateStr != "(unknown)") {
             bool ok;
             qint64 timestamp = dateStr.toLongLong(&ok);
             if (ok) {
                 info.installDate = QDateTime::fromSecsSinceEpoch(timestamp).toString(Qt::ISODate);
             }
         }
         
         m_kernels.append(info);
     }
     
     // Sort: running first, then lumus, then others
     std::sort(m_kernels.begin(), m_kernels.end(), [](const KernelInfo& a, const KernelInfo& b) {
         if (a.isRunning != b.isRunning) return a.isRunning;
         if (a.flavor != b.flavor) return a.flavor == "lumus";
         return a.version > b.version; // Newer first
     });
 }
