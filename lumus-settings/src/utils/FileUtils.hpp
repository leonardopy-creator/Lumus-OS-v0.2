 #pragma once
 
 #include <QObject>
 #include <QString>
 #include <QVariant>
 
 class FileUtils : public QObject
 {
     Q_OBJECT
     
 public:
     explicit FileUtils(QObject* parent = nullptr);
     
     // Read file
     static QString readFile(const QString& path);
     static bool readFile(const QString& path, QString& content);
     
     // Write file
     static bool writeFile(const QString& path, const QString& content);
     static bool appendFile(const QString& path, const QString& content);
     
     // File exists
     static bool exists(const QString& path);
     
     // File permissions
     static bool setPermissions(const QString& path, int permissions);
     
     // Directory operations
     static bool ensureDir(const QString& path);
     static QStringList listDir(const QString& path, const QStringList& filters = {});
     
     // Config file parsing (key=value)
     static QVariantMap parseConfigFile(const QString& path);
     static bool writeConfigFile(const QString& path, const QVariantMap& config);
     
     // System paths
     static QString homeDir();
     static QString configDir();
     static QString dataDir();
     static QString cacheDir();
 };
