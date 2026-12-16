 #include "PackageService.hpp"
 
 #include <QProcess>
 #include <QRegularExpression>
 #include <QDebug>
 
 PackageService* PackageService::s_instance = nullptr;
 
 PackageService::PackageService(QObject* parent)
     : QObject(parent)
 {
     s_instance = this;
     refresh();
 }
 
 PackageService::~PackageService()
 {
     if (s_instance == this) {
         s_instance = nullptr;
     }
 }
 
 PackageService* PackageService::instance()
 {
     return s_instance;
 }
 
 void PackageService::refresh()
 {
     loadAptUpdates();
     loadFlatpakUpdates();
     emit updatesChanged();
 }
 
 QVariantList PackageService::updates() const
 {
     QVariantList list;
     for (const auto& pkg : m_updates) {
         QVariantMap map;
         map["name"] = pkg.name;
         map["version"] = pkg.version;
         map["newVersion"] = pkg.newVersion;
         map["description"] = pkg.description;
         map["origin"] = pkg.origin;
         map["size"] = pkg.size;
         list.append(map);
     }
     return list;
 }
 
 QVariantList PackageService::search(const QString& query) const
 {
     QVariantList list;
     
     if (query.isEmpty()) return list;
     
     // Search apt
     QProcess apt;
     apt.start("apt-cache", {"search", query});
     apt.waitForFinished();
     
     QString output = QString::fromUtf8(apt.readAllStandardOutput());
     QStringList lines = output.split('\n', Qt::SkipEmptyParts);
     
     QRegularExpression re(R"(^(\S+)\s+-\s+(.+)$)");
     for (const QString& line : lines) {
         auto match = re.match(line);
         if (match.hasMatch()) {
             QVariantMap map;
             map["name"] = match.captured(1);
             map["description"] = match.captured(2);
             map["origin"] = "apt";
             list.append(map);
         }
     }
     
     // Search flatpak
     QProcess flatpak;
     flatpak.start("flatpak", {"search", query});
     flatpak.waitForFinished();
     
     output = QString::fromUtf8(flatpak.readAllStandardOutput());
     lines = output.split('\n', Qt::SkipEmptyParts);
     
     for (const QString& line : lines) {
         QStringList parts = line.split('\t');
         if (parts.count() >= 3) {
             QVariantMap map;
             map["name"] = parts[0];
             map["description"] = parts[1];
             map["origin"] = "flatpak";
             map["remote"] = parts[2];
             list.append(map);
         }
     }
     
     return list;
 }
 
 QVariantList PackageService::installed(const QString& filter) const
 {
     QVariantList list;
     
     QStringList args = {"list", "--installed"};
     if (!filter.isEmpty()) args << filter;
     
     QProcess apt;
     apt.start("apt", args);
     apt.waitForFinished();
     
     QString output = QString::fromUtf8(apt.readAllStandardOutput());
     QStringList lines = output.split('\n', Qt::SkipEmptyParts);
     
     // Skip header
     for (int i = 1; i < lines.count(); ++i) {
         QStringList parts = lines[i].split(' ', Qt::SkipEmptyParts);
         if (parts.count() >= 3) {
             QVariantMap map;
             map["name"] = parts[0];
             map["version"] = parts[1];
             map["arch"] = parts[2];
             map["origin"] = "apt";
             list.append(map);
         }
     }
     
     // Flatpak installed
     QProcess flatpak;
     flatpak.start("flatpak", {"list", "--app"});
     flatpak.waitForFinished();
     
     output = QString::fromUtf8(flatpak.readAllStandardOutput());
     lines = output.split('\n', Qt::SkipEmptyParts);
     
     for (const QString& line : lines) {
         QStringList parts = line.split('\t');
         if (parts.count() >= 4) {
             QVariantMap map;
             map["name"] = parts[0];
             map["version"] = parts[2];
             map["origin"] = "flatpak";
             map["remote"] = parts[3];
             list.append(map);
         }
     }
     
     return list;
 }
 
 bool PackageService::installPackage(const QString& name, const QString& origin)
 {
     emit operationStarted("install", name);
     
     QStringList args;
     if (origin == "flatpak") {
         args = {"flatpak", "install", "-y", "--noninteractive", "flathub", name};
     } else {
         args = {"apt", "install", "-y", name};
     }
     
     QProcess process;
     process.start("pkexec", args);
     
     // Monitor progress
     connect(&process, &QProcess::readyReadStandardOutput, [this, name, &process]() {
         QString output = QString::fromUtf8(process.readAllStandardOutput());
         // Parse progress if possible
         QRegularExpression re(R"((\d+)%)");
         auto match = re.match(output);
         if (match.hasMatch()) {
             emit operationProgress(name, match.captured(1).toInt());
         }
     });
     
     process.waitForFinished(-1);
     
     bool success = (process.exitCode() == 0);
     QString message = success ? "Installed successfully" : 
         QString::fromUtf8(process.readAllStandardError());
     
     if (success) refresh();
     emit operationFinished("install", name, success, message);
     return success;
 }
 
 bool PackageService::removePackage(const QString& name, const QString& origin)
 {
     emit operationStarted("remove", name);
     
     QStringList args;
     if (origin == "flatpak") {
         args = {"flatpak", "uninstall", "-y", "--noninteractive", name};
     } else {
         args = {"apt", "remove", "--purge", "-y", name};
         args << "autoremove" << "-y";
     }
     
     QProcess process;
     process.start("pkexec", args);
     process.waitForFinished(-1);
     
     bool success = (process.exitCode() == 0);
     QString message = success ? "Removed successfully" : 
         QString::fromUtf8(process.readAllStandardError());
     
     if (success) refresh();
     emit operationFinished("remove", name, success, message);
     return success;
 }
 
 bool PackageService::upgradePackage(const QString& name)
 {
     emit operationStarted("upgrade", name);
     
     QProcess process;
     process.start("pkexec", {"apt", "install", "--only-upgrade", "-y", name});
     process.waitForFinished(-1);
     
     bool success = (process.exitCode() == 0);
     QString message = success ? "Upgraded successfully" : 
         QString::fromUtf8(process.readAllStandardError());
     
     if (success) refresh();
     emit operationFinished("upgrade", name, success, message);
     return success;
 }
 
 bool PackageService::upgradeAll()
 {
     emit operationStarted("upgrade-all", "");
     
     QProcess process;
     process.start("pkexec", {"apt", "full-upgrade", "-y"});
     process.waitForFinished(-1);
     
     bool success = (process.exitCode() == 0);
     QString message = success ? "System upgraded successfully" : 
         QString::fromUtf8(process.readAllStandardError());
     
     // Also upgrade flatpaks
     QProcess flatpak;
     flatpak.start("pkexec", {"flatpak", "update", "-y", "--noninteractive"});
     flatpak.waitForFinished(-1);
     
     if (success) refresh();
     emit operationFinished("upgrade-all", "", success, message);
     return success;
 }
 
 QVariantList PackageService::flatpakRemotes() const
 {
     QVariantList list;
     
     QProcess flatpak;
     flatpak.start("flatpak", {"remotes", "--columns=name,url,disabled"});
     flatpak.waitForFinished();
     
     QString output = QString::fromUtf8(flatpak.readAllStandardOutput());
     QStringList lines = output.split('\n', Qt::SkipEmptyParts);
     
     for (const QString& line : lines) {
         QStringList parts = line.split('\t');
         if (parts.count() >= 3) {
             QVariantMap map;
             map["name"] = parts[0];
             map["url"] = parts[1];
             map["disabled"] = (parts[2] == "yes");
             list.append(map);
         }
     }
     
     return list;
 }
 
 bool PackageService::addFlatpakRemote(const QString& name, const QString& url)
 {
     QProcess process;
     process.start("pkexec", {"flatpak", "remote-add", "--if-not-exists", name, url});
     process.waitForFinished(-1);
     return process.exitCode() == 0;
 }
 
 bool PackageService::removeFlatpakRemote(const QString& name)
 {
     QProcess process;
     process.start("pkexec", {"flatpak", "remote-delete", name});
     process.waitForFinished(-1);
     return process.exitCode() == 0;
 }
 
 void PackageService::loadAptUpdates()
 {
     QProcess apt;
     apt.start("apt", {"list", "--upgradable"});
     apt.waitForFinished();
     
     QString output = QString::fromUtf8(apt.readAllStandardOutput());
     QStringList lines = output.split('\n', Qt::SkipEmptyParts);
     
     // Skip header
     QRegularExpression re(R"(^(\S+)/\S+\s+(\S+)\s+\[upgradable from:\s+(\S+)\])");
     for (int i = 1; i < lines.count(); ++i) {
         auto match = re.match(lines[i]);
         if (match.hasMatch()) {
             PackageInfo pkg;
             pkg.name = match.captured(1);
             pkg.newVersion = match.captured(2);
             pkg.version = match.captured(3);
             pkg.origin = "apt";
             pkg.upgradeable = true;
             m_updates.append(pkg);
         }
     }
 }
 
 void PackageService::loadFlatpakUpdates()
 {
     QProcess flatpak;
     flatpak.start("flatpak", {"update", "--app", "--dry-run"});
     flatpak.waitForFinished();
     
     QString output = QString::fromUtf8(flatpak.readAllStandardOutput());
     QStringList lines = output.split('\n', Qt::SkipEmptyParts);
     
     for (const QString& line : lines) {
         QStringList parts = line.split('\t');
         if (parts.count() >= 4) {
             PackageInfo pkg;
             pkg.name = parts[0];
             pkg.version = parts[1];
             pkg.newVersion = parts[2];
             pkg.origin = "flatpak";
             pkg.upgradeable = true;
             m_updates.append(pkg);
         }
     }
 }
