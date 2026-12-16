 #pragma once
 
 #include <QObject>
 #include <QVariant>
 #include <QList>
 
 struct KernelInfo {
     QString version;
     QString flavor;        // "lumus", "debian", "lts"
     bool isRunning = false;
     bool isInstalled = true;
     QString installDate;
     QString description;
 };
 
 class KernelModel : public QObject
 {
     Q_OBJECT
     QML_ELEMENT
     QML_SINGLETON
     
 public:
     explicit KernelModel(QObject* parent = nullptr);
     ~KernelModel() override;
     
     static KernelModel* instance();
     
     Q_INVOKABLE void refresh();
     Q_INVOKABLE QVariantList kernels() const;
     Q_INVOKABLE QString runningKernel() const;
     Q_INVOKABLE QString recommendedKernel() const;
     
     Q_INVOKABLE bool installKernel(const QString& version);
     Q_INVOKABLE bool removeKernel(const QString& version);
     Q_INVOKABLE bool setDefaultKernel(const QString& version);
     
 signals:
     void kernelsChanged();
     void operationStarted(const QString& operation);
     void operationFinished(const QString& operation, bool success, const QString& message);
     
 private:
     static KernelModel* s_instance;
     QList<KernelInfo> m_kernels;
     QString m_runningKernel;
     
     void detectKernels();
 };
