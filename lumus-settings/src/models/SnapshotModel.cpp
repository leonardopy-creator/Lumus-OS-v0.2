 #include "SnapshotModel.hpp"
 
 #include <QProcess>
 #include <QRegularExpression>
 #include <QDateTime>
 #include <QDebug>
 
 SnapshotModel* SnapshotModel::s_instance = nullptr;
 
 SnapshotModel::SnapshotModel(QObject* parent)
     : QObject(parent)
 {
     s_instance = this;
     refresh();
 }
 
 SnapshotModel::~SnapshotModel()
 {
     if (s_instance == this) {
         s_instance = nullptr;
     }
 }
 
 SnapshotModel* SnapshotModel::instance()
 {
     return s_instance;
 }
 
 void SnapshotModel::refresh()
 {
     loadSnapshots("root");
     loadSnapshots("home");
     emit snapshotsChanged();
 }
 
 QVariantList SnapshotModel::snapshots(const QString& config) const
 {
     QVariantList list;
     const auto& snapshots = (config == "home") ? m_homeSnapshots : m_rootSnapshots;
     
     for (const auto& snap : snapshots) {
         QVariantMap map;
         map["config"] = snap.config;
         map["number"] = snap.number;
         map["type"] = snap.type;
         map["date"] = snap.date;
         map["description"] = snap.description;
         map["cleanup"] = snap.cleanup;
         map["size"] = snap.size;
         map["sizeHuman"] = formatSize(snap.size);
         list.append(map);
     }
     return list;
 }
 
 QVariantList SnapshotModel::configs() const
 {
     QVariantList list;
     
     QVariantMap root;
     root["name"] = "root";
     root["displayName"] = "System (/)";
     root["mountPoint"] = "/";
     root["count"] = m_rootSnapshots.count();
     list.append(root);
     
     QVariantMap home;
     home["name"] = "home";
     home["displayName"] = "Home (/home)";
     home["mountPoint"] = "/home";
     home["count"] = m_homeSnapshots.count();
     list.append(home);
     
     return list;
 }
 
 QVariantMap SnapshotModel::configInfo(const QString& config) const
 {
     QVariantMap info;
     const auto& snapshots = (config == "home") ? m_homeSnapshots : m_rootSnapshots;
     
     info["name"] = config;
     info["count"] = snapshots.count();
     info["mountPoint"] = (config == "home") ? "/home" : "/";
     
     // Get config details from snapper
     QProcess process;
     process.start("snapper", {"-c", config, "get-config"});
     process.waitForFinished();
     
     QString output = QString::fromUtf8(process.readAllStandardOutput());
     QRegularExpression re(R"((\S+)\s*\|\s*(.+))");
     auto it = re.globalMatch(output);
     while (it.hasNext()) {
         auto match = it.next();
         info[match.captured(1).trimmed()] = match.captured(2).trimmed();
     }
     
     return info;
 }
 
 bool SnapshotModel::createSnapshot(const QString& config, const QString& description, const QString& type)
 {
     emit operationStarted("create");
     
     QStringList args = {"-c", config, "create", "--description", description, "--type", type};
     QProcess process;
     process.start("pkexec", {"snapper"} + args);
     process.waitForFinished(-1);
     
     bool success = (process.exitCode() == 0);
     QString message = success ? "Snapshot created successfully" : 
         QString::fromUtf8(process.readAllStandardError());
     
     if (success) refresh();
     emit operationFinished("create", success, message);
     return success;
 }
 
 bool SnapshotModel::deleteSnapshot(const QString& config, int number)
 {
     emit operationStarted("delete");
     
     QStringList args = {"-c", config, "delete", QString::number(number)};
     QProcess process;
     process.start("pkexec", {"snapper"} + args);
     process.waitForFinished(-1);
     
     bool success = (process.exitCode() == 0);
     QString message = success ? "Snapshot deleted successfully" : 
         QString::fromUtf8(process.readAllStandardError());
     
     if (success) refresh();
     emit operationFinished("delete", success, message);
     return success;
 }
 
 bool SnapshotModel::rollbackSnapshot(const QString& config, int number)
 {
     emit operationStarted("rollback");
     
     // Snapper rollout requires bootloader integration
     // For now, show instructions
     QString message = "Rollback requires reboot. Use: snapper -c " + config + " undochange " + QString::number(number) + "..0";
     
     // Execute undochange
     QStringList args = {"-c", config, "undochange", QString::number(number) + "..0"};
     QProcess process;
     process.start("pkexec", {"snapper"} + args);
     process.waitForFinished(-1);
     
     bool success = (process.exitCode() == 0);
     if (success) {
         message = "Rollback prepared. Reboot to complete.";
         refresh();
     } else {
         message = QString::fromUtf8(process.readAllStandardError());
     }
     
     emit operationFinished("rollback", success, message);
     return success;
 }
 
 void SnapshotModel::loadSnapshots(const QString& config)
 {
     QProcess process;
     process.start("snapper", {"-c", config, "list", "--disable-used-space"});
     process.waitForFinished();
     
     QString output = QString::fromUtf8(process.readAllStandardOutput());
     auto snapshots = parseSnapperOutput(output);
     
     if (config == "home") {
         m_homeSnapshots = snapshots;
     } else {
         m_rootSnapshots = snapshots;
     }
 }
 
 QList<SnapshotInfo> SnapshotModel::parseSnapperOutput(const QString& output)
 {
     QList<SnapshotInfo> snapshots;
     QStringList lines = output.split('\n', Qt::SkipEmptyParts);
     
     // Skip header lines (usually 2 lines)
     int startIdx = 0;
     for (int i = 0; i < lines.count(); ++i) {
         if (lines[i].contains("Type") && lines[i].contains("#")) {
             startIdx = i + 1;
             break;
         }
     }
     
     QRegularExpression re(R"(^\s*(\d+)\s+(\S+)\s+(\S+)\s+(\S+\s+\S+)\s+(\d+)\s+(.+)$)");
     
     for (int i = startIdx; i < lines.count(); ++i) {
         auto match = re.match(lines[i]);
         if (match.hasMatch()) {
             SnapshotInfo snap;
             snap.number = match.captured(1).toInt();
             snap.type = match.captured(2);
             snap.cleanup = match.captured(3);
             snap.date = match.captured(4);
             snap.size = match.captured(5).toLongLong();
             snap.description = match.captured(6).trimmed();
             snapshots.append(snap);
         }
     }
     
     return snapshots;
 }
 
 QString SnapshotModel::formatSize(qint64 bytes)
 {
     const qint64 KB = 1024;
     const qint64 MB = KB * 1024;
     const qint64 GB = MB * 1024;
     
     if (bytes >= GB) return QString::asprintf("%.1f GB", bytes / double(GB));
     if (bytes >= MB) return QString::asprintf("%.1f MB", bytes / double(MB));
     if (bytes >= KB) return QString::asprintf("%.1f KB", bytes / double(KB));
     return QString::asprintf("%lld B", bytes);
 }
