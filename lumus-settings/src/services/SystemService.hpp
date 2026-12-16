 #pragma once
 
 #include <QObject>
 #include <QVariant>
 
 class SystemService : public QObject
 {
     Q_OBJECT
     QML_ELEMENT
     QML_SINGLETON
     
 public:
     explicit SystemService(QObject* parent = nullptr);
     ~SystemService() override;
     
     static SystemService* instance();
     
     Q_INVOKABLE QVariantMap systemInfo() const;
     Q_INVOKABLE QVariantMap cpuInfo() const;
     Q_INVOKABLE QVariantMap memoryInfo() const;
     Q_INVOKABLE QVariantMap gpuInfo() const;
     Q_INVOKABLE QVariantMap diskInfo() const;
     Q_INVOKABLE QString kernelVersion() const;
     Q_INVOKABLE QString osVersion() const;
     
     Q_INVOKABLE bool setCpuGovernor(const QString& governor);
     Q_INVOKABLE QString currentCpuGovernor() const;
     
     Q_INVOKABLE bool enableService(const QString& service);
     Q_INVOKABLE bool disableService(const QString& service);
     Q_INVOKABLE bool restartService(const QString& service);
     Q_INVOKABLE QString serviceStatus(const QString& service) const;
     
     Q_INVOKABLE bool applySysctl(const QString& key, const QString& value);
     Q_INVOKABLE QString readSysctl(const QString& key) const;
     
 signals:
     void systemInfoChanged();
     
 private:
     static SystemService* s_instance;
     
     QString readFile(const QString& path) const;
 };
