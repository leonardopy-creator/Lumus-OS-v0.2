 #pragma once
 
 #include <QObject>
 #include <QString>
 #include <QQmlEngine>
 
 class LumusSettings : public QObject
 {
     Q_OBJECT
     QML_ELEMENT
     QML_SINGLETON
     
 public:
     enum SettingsPage {
         DriversPage = 0,
         GameModePage = 1,
         SnapshotsPage = 2,
         KernelPage = 3,
         UpdatesPage = 4,
         AboutPage = 5
     };
     Q_ENUM(SettingsPage)
     
     static LumusSettings* instance();
     
     explicit LumusSettings(QObject* parent = nullptr);
     ~LumusSettings() override;
     
     Q_INVOKABLE void navigateToPage(const QString& pageName);
     Q_INVOKABLE void navigateToPage(int pageIndex);
     Q_INVOKABLE QString currentPage() const;
     
     Q_INVOKABLE void handleActivate(const QStringList& arguments);
     
     // Properties
     Q_PROPERTY(QString version READ version CONSTANT)
     Q_PROPERTY(QString codename READ codename CONSTANT)
     Q_PROPERTY(QString baseDistro READ baseDistro CONSTANT)
     
     QString version() const { return QStringLiteral("1.0.0"); }
     QString codename() const { return QStringLiteral("lumen"); }
     QString baseDistro() const { return QStringLiteral("Debian 13 (Trixie)"); }
     
 signals:
     void currentPageChanged(int page);
     
 private:
     static LumusSettings* s_instance;
     int m_currentPage = DriversPage;
 };
