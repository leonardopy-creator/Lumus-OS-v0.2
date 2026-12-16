 #include "LumusSettings.hpp"
 
 LumusSettings* LumusSettings::s_instance = nullptr;
 
 LumusSettings::LumusSettings(QObject* parent)
     : QObject(parent)
 {
     s_instance = this;
 }
 
 LumusSettings::~LumusSettings()
 {
     if (s_instance == this) {
         s_instance = nullptr;
     }
 }
 
 LumusSettings* LumusSettings::instance()
 {
     return s_instance;
 }
 
 void LumusSettings::navigateToPage(const QString& pageName)
 {
     int page = DriversPage;
     
     if (pageName.compare("drivers", Qt::CaseInsensitive) == 0) page = DriversPage;
     else if (pageName.compare("gamemode", Qt::CaseInsensitive) == 0) page = GameModePage;
     else if (pageName.compare("snapshots", Qt::CaseInsensitive) == 0) page = SnapshotsPage;
     else if (pageName.compare("kernel", Qt::CaseInsensitive) == 0) page = KernelPage;
     else if (pageName.compare("updates", Qt::CaseInsensitive) == 0) page = UpdatesPage;
     else if (pageName.compare("about", Qt::CaseInsensitive) == 0) page = AboutPage;
     
     navigateToPage(page);
 }
 
 void LumusSettings::navigateToPage(int pageIndex)
 {
     if (pageIndex >= DriversPage && pageIndex <= AboutPage && m_currentPage != pageIndex) {
         m_currentPage = pageIndex;
         emit currentPageChanged(m_currentPage);
     }
 }
 
 QString LumusSettings::currentPage() const
 {
     switch (m_currentPage) {
         case DriversPage: return QStringLiteral("drivers");
         case GameModePage: return QStringLiteral("gamemode");
         case SnapshotsPage: return QStringLiteral("snapshots");
         case KernelPage: return QStringLiteral("kernel");
         case UpdatesPage: return QStringLiteral("updates");
         case AboutPage: return QStringLiteral("about");
     }
     return QStringLiteral("drivers");
 }
 
 void LumusSettings::handleActivate(const QStringList& arguments)
 {
     if (arguments.size() > 1) {
         navigateToPage(arguments[1]);
     }
     
     // TODO: Show window if hidden
 }
