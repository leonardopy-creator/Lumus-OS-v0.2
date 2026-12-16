 #pragma once
 
 #include <QObject>
 #include <QVariant>
 #include <QList>
 
 struct SnapshotInfo {
     QString config;        // "root" or "home"
     int number = 0;
     QString type;          // "single", "pre", "post", "timeline"
     QString date;          // ISO date string
     QString description;
     QString cleanup;       // "number", "timeline", "empty-pre-post"
     qint64 size = 0;       // Size in bytes
 };
 
 class SnapshotModel : public QObject
 {
     Q_OBJECT
     QML_ELEMENT
     QML_SINGLETON
     
 public:
     explicit SnapshotModel(QObject* parent = nullptr);
     ~SnapshotModel() override;
     
     static SnapshotModel* instance();
     
     Q_INVOKABLE void refresh();
     Q_INVOKABLE QVariantList snapshots(const QString& config = "root") const;
     Q_INVOKABLE QVariantList configs() const;
     Q_INVOKABLE QVariantMap configInfo(const QString& config) const;
     
     Q_INVOKABLE bool createSnapshot(const QString& config, const QString& description, const QString& type = "single");
     Q_INVOKABLE bool deleteSnapshot(const QString& config, int number);
     Q_INVOKABLE bool rollbackSnapshot(const QString& config, int number);
     
 signals:
     void snapshotsChanged();
     void operationStarted(const QString& operation);
     void operationFinished(const QString& operation, bool success, const QString& message);
     
 private:
     static SnapshotModel* s_instance;
     QList<SnapshotInfo> m_rootSnapshots;
     QList<SnapshotInfo> m_homeSnapshots;
     
     void loadSnapshots(const QString& config);
     QList<SnapshotInfo> parseSnapperOutput(const QString& output);
 };
