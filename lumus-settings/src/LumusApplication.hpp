 #pragma once
 
 #include <KApplication>
 
 class LumusApplication : public KApplication
 {
     Q_OBJECT
 
 public:
     explicit LumusApplication(int &argc, char **argv);
     ~LumusApplication() override = default;
 
     // Handle DBus activation
     bool handleActivate(const QStringList &arguments, const QString &workingDirectory) override;
 };
