 #pragma once
 
 #include <QObject>
 #include <QString>
 #include <QVariant>
 
 class ProcessUtils : public QObject
 {
     Q_OBJECT
     
 public:
     explicit ProcessUtils(QObject* parent = nullptr);
     
     // Run command synchronously
     static QVariantMap runSync(const QString& program, const QStringList& arguments, int timeout = 30000);
     
     // Run command asynchronously with callbacks
     static void runAsync(const QString& program, const QStringList& arguments, 
                          std::function<void(int, const QString&, const QString&)> callback);
     
     // Run with pkexec for root
     static QVariantMap runAsRoot(const QString& program, const QStringList& arguments, int timeout = 60000);
     static void runAsRootAsync(const QString& program, const QStringList& arguments,
                                std::function<void(int, const QString&, const QString&)> callback);
 };
