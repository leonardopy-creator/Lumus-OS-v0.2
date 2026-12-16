 #include "LumusApplication.hpp"
 
 #include <QQmlApplicationEngine>
 #include "LumusSettings.hpp"
 
 LumusApplication::LumusApplication(int &argc, char **argv)
     : KApplication(argc, argv)
 {
 }
 
 bool LumusApplication::handleActivate(const QStringList &arguments, const QString &workingDirectory)
 {
     Q_UNUSED(workingDirectory);
     
     // Forward activation to LumusSettings singleton
     if (LumusSettings::instance()) {
         LumusSettings::instance()->handleActivate(arguments);
     }
     
     return true;
 }
