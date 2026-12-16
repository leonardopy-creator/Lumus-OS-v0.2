 #pragma once
 
 #include <QObject>
 #include <QString>
 #include <QList>
 
 struct GpuInfo {
     QString vendor;        // "nvidia", "amd", "intel"
     QString name;          // Device name
     QString driver;        // Current driver
     QString recommendedDriver; // Recommended driver
     bool isActive = false; // Currently in use
     QString pciId;
     QString temperature;
     QString memoryUsed;
     QString memoryTotal;
 };
 
 class GpuModel : public QObject
 {
     Q_OBJECT
     QML_ELEMENT
     QML_SINGLETON
     
 public:
     explicit GpuModel(QObject* parent = nullptr);
     ~GpuModel() override;
     
     static GpuModel* instance();
     
     Q_INVOKABLE void refresh();
     Q_INVOKABLE QVariantList gpus() const;
     Q_INVOKABLE QString recommendedDriverForVendor(const QString& vendor) const;
     Q_INVOKABLE bool installDriver(const QString& vendor);
     Q_INVOKABLE bool removeDriver(const QString& vendor);
     
     Q_PROPERTY(bool hasNvidia READ hasNvidia NOTIFY gpusChanged)
     Q_PROPERTY(bool hasAmd READ hasAmd NOTIFY gpusChanged)
     Q_PROPERTY(bool hasIntel READ hasIntel NOTIFY gpusChanged)
     
     bool hasNvidia() const { return m_hasNvidia; }
     bool hasAmd() const { return m_hasAmd; }
     bool hasIntel() const { return m_hasIntel; }
     
 signals:
     void gpusChanged();
     void driverInstallationStarted(const QString& vendor);
     void driverInstallationFinished(const QString& vendor, bool success, const QString& message);
     
 private:
     static GpuModel* s_instance;
     QList<GpuInfo> m_gpus;
     bool m_hasNvidia = false;
     bool m_hasAmd = false;
     bool m_hasIntel = false;
     
     void detectGpus();
     void updateGpuFlags();
 };
