 cmake_minimum_required(VERSION 3.22)
 project(lumus-settings VERSION 1.0.0 LANGUAGES CXX)
 
 set(CMAKE_CXX_STANDARD 20)
 set(CMAKE_CXX_STANDARD_REQUIRED ON)
 
 # Qt6
 find_package(Qt6 6.6 REQUIRED COMPONENTS
     Core
     Gui
     Widgets
     Quick
     QuickControls2
     QuickTemplates2
     Svg
     DBus
     Network
 )
 
 # KDE Frameworks 6
 find_package(KF6 6.0 REQUIRED COMPONENTS
     Kirigami2
     KConfig
     KCoreAddons
     KI18n
     KDBusAddons
     KPackage
     KService
     KFileMetaData
     Solid
 )
 
 # Systemd
 find_package(PkgConfig REQUIRED)
 pkg_check_modules(SYSTEMD REQUIRED libsystemd)
 
 # AppStream
 find_package(Qt6 6.6 REQUIRED COMPONENTS Xml)
 
 # Install directories
 set(INSTALL_BINDIR "bin")
 set(INSTALL_LIBDIR "lib")
 set(INSTALL_DATAROOTDIR "share")
 set(INSTALL_APPDIR "${INSTALL_DATAROOTDIR}/applications")
 set(INSTALL_METADATADIR "${INSTALL_DATAROOTDIR}/metainfo")
 set(INSTALL_ICONDIR "${INSTALL_DATAROOTDIR}/icons/hicolor")
 set(INSTALL_DOCDIR "${INSTALL_DATAROOTDIR}/doc/${PROJECT_NAME}")
 
 # Source files
 set(SOURCES
     src/main.cpp
     src/LumusApplication.cpp
     src/LumusSettings.cpp
     src/pages/DriversPage.cpp
     src/pages/GameModePage.cpp
     src/pages/SnapshotsPage.cpp
     src/pages/KernelPage.cpp
     src/pages/UpdatesPage.cpp
     src/pages/AboutPage.cpp
     src/models/GpuModel.cpp
     src/models/SnapshotModel.cpp
     src/models/KernelModel.cpp
     src/services/SystemService.cpp
     src/services/PackageService.cpp
     src/utils/ProcessUtils.cpp
     src/utils/FileUtils.cpp
 )
 
 # QML files
 set(QML_FILES
     qml/main.qml
     qml/pages/DriversPage.qml
     qml/pages/GameModePage.qml
     qml/pages/SnapshotsPage.qml
     qml/pages/KernelPage.qml
     qml/pages/UpdatesPage.qml
     qml/pages/AboutPage.qml
     qml/components/SettingCard.qml
     qml/components/StatusIndicator.qml
     qml/components/ActionButton.qml
 )
 
 # Resources
 qt6_add_resources(RESOURCES
     PREFIX "/"
     BASE "${CMAKE_CURRENT_SOURCE_DIR}"
     FILES
         ${QML_FILES}
         assets/logo.svg
         assets/lumus-icon.svg
 )
 
 # Executable
 add_executable(lumus-settings
     ${SOURCES}
     ${RESOURCES}
 )
 
 target_link_libraries(lumus-settings PRIVATE
     Qt6::Core
     Qt6::Gui
     Qt6::Widgets
     Qt6::Quick
     Qt6::QuickControls2
     Qt6::QuickTemplates2
     Qt6::Svg
     Qt6::DBus
     Qt6::Network
     KF6::Kirigami2
     KF6::KConfigCore
     KF6::KCoreAddons
     KF6::KI18n
     KF6::KDBusAddons
     KF6::KPackage
     KF6::KService
     KF6::KFileMetaData
     KF6::Solid
     ${SYSTEMD_LIBRARIES}
 )
 
 target_include_directories(lumus-settings PRIVATE
     ${CMAKE_CURRENT_SOURCE_DIR}/src
 )
 
 # Desktop file
 configure_file(
     ${CMAKE_CURRENT_SOURCE_DIR}/data/lumus-settings.desktop.in
     ${CMAKE_CURRENT_BINARY_DIR}/lumus-settings.desktop
     @ONLY
 )
 
 # AppStream metainfo
 configure_file(
     ${CMAKE_CURRENT_SOURCE_DIR}/data/org.lumus.settings.metainfo.xml.in
     ${CMAKE_CURRENT_BINARY_DIR}/org.lumus.settings.metainfo.xml
     @ONLY
 )
 
 # Install
 install(TARGETS lumus-settings
     RUNTIME DESTINATION ${INSTALL_BINDIR}
 )
 
 install(FILES
     ${CMAKE_CURRENT_BINARY_DIR}/lumus-settings.desktop
     DESTINATION ${INSTALL_APPDIR}
 )
 
 install(FILES
     ${CMAKE_CURRENT_BINARY_DIR}/org.lumus.settings.metainfo.xml
     DESTINATION ${INSTALL_METADATADIR}
 )
 
 install(FILES
     assets/lumus-icon.svg
     DESTINATION ${INSTALL_ICONDIR}/scalable/apps
     RENAME org.lumus.settings.svg
 )
 
 install(FILES
     assets/logo.svg
     DESTINATION ${INSTALL_ICONDIR}/scalable/apps
     RENAME org.lumus.settings.logo.svg
 )
 
 # DBus activation
 install(FILES
     data/org.lumus.settings.service
     DESTINATION ${INSTALL_DATAROOTDIR}/dbus-1/services
 )
 
 # Polkit policy
 install(FILES
     data/org.lumus.settings.policy
     DESTINATION ${INSTALL_DATAROOTDIR}/polkit-1/actions
 )
 
 # CMake config
 include(CMakePackageConfigHelpers)
 write_basic_package_version_file(
     ${CMAKE_CURRENT_BINARY_DIR}/LumusSettingsConfigVersion.cmake
     VERSION ${PROJECT_VERSION}
     COMPATIBILITY SameMajorVersion
 )
 
 configure_package_config_file(
     ${CMAKE_CURRENT_SOURCE_DIR}/cmake/LumusSettingsConfig.cmake.in
     ${CMAKE_CURRENT_BINARY_DIR}/LumusSettingsConfig.cmake
     INSTALL_DESTINATION ${INSTALL_LIBDIR}/cmake/LumusSettings
 )
 
 install(FILES
     ${CMAKE_CURRENT_BINARY_DIR}/LumusSettingsConfig.cmake
     ${CMAKE_CURRENT_BINARY_DIR}/LumusSettingsConfigVersion.cmake
     DESTINATION ${INSTALL_LIBDIR}/cmake/LumusSettings
 )
