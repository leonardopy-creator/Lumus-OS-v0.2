 #pragma once
 
 #include <QObject>
 #include <QVariant>
 
 struct PackageInfo {
     QString name;
     QString version;
     QString description;
     QString origin;        // "apt", "flatpak", "snap"
     bool installed = false;
     bool upgradeable = false;
     QString newVersion;
     qint64 size = 0;
 };
 
 class PackageService : public QObject
 {
     Q_OBJECT
     QML_ELEMENT
     QML_SINGLETON
     
 public:
     explicit PackageService(QObject* parent = nullptr);
     ~PackageService() override;
     
     static PackageService* instance();
     
     Q_INVOKABLE void refresh();
     Q_INVOKABLE QVariantList updates() const;
     Q_INVOKABLE QVariantList search(const QString& query) const;
     Q_INVOKABLE QVariantList installed(const QString& filter = "") const;
     
     Q_INVOKABLE bool installPackage(const QString& name, const QString& origin = "apt");
     Q_INVOKABLE bool removePackage(const QString& name, const QString& origin = "apt");
     Q_INVOKABLE bool upgradePackage(const QString& name);
     Q_INVOKABLE bool upgradeAll();
     
     Q_INVOKABLE QVariantList flatpakRemotes() const;
     Q_INVOKABLE bool addFlatpakRemote(const QString& name, const QString& url);
     Q_INVOKABLE bool removeFlatpakRemote(const QString& name);
     
 signals:
     void updatesChanged();
     void operationStarted(const QString& operation, const QString& package);
     void operationProgress(const QString& package, int progress);
     void operationFinished(const QString& operation, const QString& package, bool success, const QString& message);
     
 private:
     static PackageService* s_instance;
     QList<PackageInfo> m_updates;
     
     void loadAptUpdates();
     void loadFlatpakUpdates();
 };
