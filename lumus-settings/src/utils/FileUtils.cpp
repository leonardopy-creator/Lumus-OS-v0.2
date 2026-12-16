 #include "FileUtils.hpp"
 
 #include <QFile>
 #include <QDir>
 #include <QStandardPaths>
 #include <QTextStream>
 
 FileUtils::FileUtils(QObject* parent)
     : QObject(parent)
 {
 }
 
 QString FileUtils::readFile(const QString& path)
 {
     QString content;
     readFile(path, content);
     return content;
 }
 
 bool FileUtils::readFile(const QString& path, QString& content)
 {
     QFile file(path);
     if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
         return false;
     }
     
     QTextStream stream(&file);
     stream.setEncoding(QStringConverter::Utf8);
     content = stream.readAll();
     return true;
 }
 
 bool FileUtils::writeFile(const QString& path, const QString& content)
 {
     QFile file(path);
     if (!file.open(QIODevice::WriteOnly | QIODevice::Text | QIODevice::Truncate)) {
         return false;
     }
     
     QTextStream stream(&file);
     stream.setEncoding(QStringConverter::Utf8);
     stream << content;
     return true;
 }
 
 bool FileUtils::appendFile(const QString& path, const QString& content)
 {
     QFile file(path);
     if (!file.open(QIODevice::WriteOnly | QIODevice::Text | QIODevice::Append)) {
         return false;
     }
     
     QTextStream stream(&file);
     stream.setEncoding(QStringConverter::Utf8);
     stream << content;
     return true;
 }
 
 bool FileUtils::exists(const QString& path)
 {
     return QFile::exists(path);
 }
 
 bool FileUtils::setPermissions(const QString& path, int permissions)
 {
     return QFile::setPermissions(path, static_cast<QFile::Permissions>(permissions));
 }
 
 bool FileUtils::ensureDir(const QString& path)
 {
     QDir dir;
     return dir.mkpath(path);
 }
 
 QStringList FileUtils::listDir(const QString& path, const QStringList& filters)
 {
     QDir dir(path);
     if (!dir.exists()) return {};
     
     QStringList nameFilters = filters.isEmpty() ? QStringList() << "*" : filters;
     return dir.entryList(nameFilters, QDir::Files | QDir::Dirs | QDir::NoDotAndDotDot);
 }
 
 QVariantMap FileUtils::parseConfigFile(const QString& path)
 {
     QVariantMap config;
     
     QString content = readFile(path);
     QStringList lines = content.split('\n');
     
     for (const QString& line : lines) {
         QString trimmed = line.trimmed();
         if (trimmed.isEmpty() || trimmed.startsWith('#') || trimmed.startsWith(';')) {
             continue;
         }
         
         int eqPos = trimmed.indexOf('=');
         if (eqPos > 0) {
             QString key = trimmed.left(eqPos).trimmed();
             QString value = trimmed.mid(eqPos + 1).trimmed();
             
             // Remove quotes
             if ((value.startsWith('"') && value.endsWith('"')) ||
                 (value.startsWith('\'') && value.endsWith('\''))) {
                 value = value.mid(1, value.length() - 2);
             }
             
             config[key] = value;
         }
     }
     
     return config;
 }
 
 bool FileUtils::writeConfigFile(const QString& path, const QVariantMap& config)
 {
     QString content;
     
     for (auto it = config.constBegin(); it != config.constEnd(); ++it) {
         QString value = it.value().toString();
         if (value.contains(' ') || value.contains('\t') || value.contains('#')) {
             value = "\"" + value + "\"";
         }
         content += it.key() + "=" + value + "\n";
     }
     
     return writeFile(path, content);
 }
 
 QString FileUtils::homeDir()
 {
     return QDir::homePath();
 }
 
 QString FileUtils::configDir()
 {
     return QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
 }
 
 QString FileUtils::dataDir()
 {
     return QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
 }
 
 QString FileUtils::cacheDir()
 {
     return QStandardPaths::writableLocation(QStandardPaths::CacheLocation);
 }
