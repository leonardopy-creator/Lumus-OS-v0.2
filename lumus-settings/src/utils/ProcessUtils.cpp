 #include "ProcessUtils.hpp"
 
 #include <QProcess>
 #include <QTimer>
 #include <functional>
 
 ProcessUtils::ProcessUtils(QObject* parent)
     : QObject(parent)
 {
 }
 
 QVariantMap ProcessUtils::runSync(const QString& program, const QStringList& arguments, int timeout)
 {
     QProcess process;
     process.start(program, arguments);
     
     if (!process.waitForStarted(5000)) {
         return {{"exitCode", -1}, {"stdout", ""}, {"stderr", "Process failed to start"}, {"success", false}};
     }
     
     if (!process.waitForFinished(timeout)) {
         process.kill();
         process.waitForFinished(1000);
         return {{"exitCode", -1}, {"stdout", QString::fromUtf8(process.readAllStandardOutput())}, 
                 {"stderr", "Process timed out"}, {"success", false}};
     }
     
     return {{"exitCode", process.exitCode()}, 
             {"stdout", QString::fromUtf8(process.readAllStandardOutput())},
             {"stderr", QString::fromUtf8(process.readAllStandardError())},
             {"success", process.exitCode() == 0}};
 }
 
 void ProcessUtils::runAsync(const QString& program, const QStringList& arguments,
                             std::function<void(int, const QString&, const QString&)> callback)
 {
     auto* process = new QProcess();
     
     QObject::connect(process, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished),
                      [process, callback](int exitCode, QProcess::ExitStatus status) {
         QString stdout = QString::fromUtf8(process->readAllStandardOutput());
         QString stderr = QString::fromUtf8(process->readAllStandardError());
         callback(exitCode, stdout, stderr);
         process->deleteLater();
     });
     
     process->start(program, arguments);
     
     if (!process->waitForStarted(5000)) {
         callback(-1, "", "Process failed to start");
         process->deleteLater();
     }
 }
 
 QVariantMap ProcessUtils::runAsRoot(const QString& program, const QStringList& arguments, int timeout)
 {
     QStringList fullArgs = {program};
     fullArgs.append(arguments);
     return runSync("pkexec", fullArgs, timeout);
 }
 
 void ProcessUtils::runAsRootAsync(const QString& program, const QStringList& arguments,
                                   std::function<void(int, const QString&, const QString&)> callback)
 {
     QStringList fullArgs = {program};
     fullArgs.append(arguments);
     runAsync("pkexec", fullArgs, callback);
 }
