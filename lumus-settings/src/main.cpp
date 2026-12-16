 #include <QGuiApplication>
 #include <QQmlApplicationEngine>
 #include <QQmlContext>
 #include <QIcon>
 #include <QCommandLineParser>
 #include <QStandardPaths>
 #include <KLocalizedString>
 #include <KDBusService>
 
 #include "LumusApplication.hpp"
 #include "LumusSettings.hpp"
 #include "models/GpuModel.hpp"
 #include "models/SnapshotModel.hpp"
 #include "models/KernelModel.hpp"
 #include "services/SystemService.hpp"
 #include "services/PackageService.hpp"
 
 int main(int argc, char *argv[])
 {
     QGuiApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
     QGuiApplication::setAttribute(Qt::AA_UseHighDpiPixmaps);
     QGuiApplication::setDesktopFileName("org.lumus.settings");
     
     LumusApplication app(argc, argv);
     app.setApplicationName("Lumus Settings");
     app.setApplicationDisplayName(i18n("Lumus Settings"));
     app.setApplicationVersion("1.0.0");
     app.setOrganizationName("Lumus OS");
     app.setOrganizationDomain("lumus-os.org");
     app.setWindowIcon(QIcon(":/assets/lumus-icon.svg"));
     
     // Command line parser
     QCommandLineParser parser;
     parser.setApplicationDescription(i18n("Lumus OS System Settings"));
     parser.addHelpOption();
     parser.addVersionOption();
     parser.addOption({{"p", "page"}, i18n("Open specific page"), i18n("page")});
     parser.process(app);
     
     // DBus service (single instance)
     KDBusService service(KDBusService::Unique);
     
     // QML Engine
     QQmlApplicationEngine engine;
     
     // Register C++ types
     qmlRegisterSingletonInstance("org.lumus.settings", 1, 0, "LumusSettings", LumusSettings::instance());
     qmlRegisterSingletonInstance("org.lumus.settings", 1, 0, "GpuModel", GpuModel::instance());
     qmlRegisterSingletonInstance("org.lumus.settings", 1, 0, "SnapshotModel", SnapshotModel::instance());
     qmlRegisterSingletonInstance("org.lumus.settings", 1, 0, "KernelModel", KernelModel::instance());
     qmlRegisterSingletonInstance("org.lumus.settings", 1, 0, "SystemService", SystemService::instance());
     qmlRegisterSingletonInstance("org.lumus.settings", 1, 0, "PackageService", PackageService::instance());
     
     // Register enums
     qmlRegisterUncreatableMetaObject(
         LumusSettings::staticMetaObject,
         "org.lumus.settings", 1, 0,
         "SettingsPage", "Enum only"
     );
     
     // Load QML
     const QUrl url(QStringLiteral("qrc:/qml/main.qml"));
     QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                      &app, [url](QObject *obj, const QUrl &objUrl) {
         if (!obj && url == objUrl)
             QCoreApplication::exit(-1);
     }, Qt::QueuedConnection);
     
     engine.load(url);
     
     if (engine.rootObjects().isEmpty())
         return -1;
     
     // Handle page navigation from command line
     if (parser.isSet("page")) {
         LumusSettings::instance()->navigateToPage(parser.value("page"));
     }
     
     return app.exec();
 }
