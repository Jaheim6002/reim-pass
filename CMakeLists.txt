cmake_minimum_required(VERSION 3.16)
project(reim-pass LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Release)
endif()

option(REIM_BUILD_TUI "Build reim-pass (ncurses TUI)" ON)
option(REIM_BUILD_GUI "Build reim-pass-gui (Qt Quick / QML GUI)" ON)

if(NOT REIM_BUILD_TUI AND NOT REIM_BUILD_GUI)
    message(FATAL_ERROR "Enable at least one of REIM_BUILD_TUI / REIM_BUILD_GUI")
endif()

#
# Common dependencies & core
#
find_package(PkgConfig REQUIRED)
pkg_check_modules(SODIUM REQUIRED IMPORTED_TARGET libsodium)
pkg_check_modules(SQLITE REQUIRED IMPORTED_TARGET sqlite3)
pkg_check_modules(JSON   REQUIRED IMPORTED_TARGET nlohmann_json)

add_library(reim-core STATIC
    src/core/merge.cpp
    src/core/config.cpp
    src/core/context.cpp
)

target_include_directories(reim-core PUBLIC ${CMAKE_SOURCE_DIR}/src)

target_link_libraries(reim-core PUBLIC
    PkgConfig::SODIUM
    PkgConfig::SQLITE
    PkgConfig::JSON
)

target_compile_options(reim-core PRIVATE -Wall -Wextra)

include(GNUInstallDirs)

#
# TUI: reim-pass
#
if(REIM_BUILD_TUI)
    pkg_check_modules(NCURSES REQUIRED IMPORTED_TARGET ncurses)

    add_executable(reim-pass
        src/tui/start.cpp
        src/tui/manager.cpp
    )

    target_link_libraries(reim-pass PRIVATE
        reim-core
        PkgConfig::NCURSES
    )

    target_compile_options(reim-pass PRIVATE -Wall -Wextra)

    install(TARGETS reim-pass RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
endif()

#
# GUI: reim-pass-gui
#
if(REIM_BUILD_GUI)
    find_package(Qt6 REQUIRED COMPONENTS Quick)
    qt_standard_project_setup(REQUIRES 6.5)

    qt_add_executable(reim-pass-gui MACOSX_BUNDLE
        src/gui/start.cpp
    )

    set_source_files_properties(
        ${CMAKE_CURRENT_SOURCE_DIR}/qml/themes/Theme.qml
        ${CMAKE_CURRENT_SOURCE_DIR}/qml/assets/Icons.qml
        PROPERTIES QT_QML_SINGLETON_TYPE TRUE
    )

    qt_add_qml_module(reim-pass-gui
        URI ReimPass
        VERSION 1.0
        QML_FILES
            qml/StartWindow.qml
            qml/ManagerWindow.qml
            qml/SidebarButton.qml
            qml/ToolbarButton.qml
            qml/EchoButton.qml
            qml/themes/Theme.qml
            qml/assets/Icons.qml
        RESOURCES
            assets/icons/icon.svg
            assets/icons/logo.svg
            assets/icons/streamline/key.svg
            assets/icons/streamline/cog.svg
            assets/icons/streamline/cloud.svg
            assets/icons/streamline/add.svg
            assets/icons/streamline/bin.svg
            assets/icons/streamline/edit.svg
            assets/icons/streamline/copy.svg
            assets/icons/streamline/eye-closed.svg
            assets/icons/streamline/eye-open.svg
        SOURCES
            src/gui/qml/login.hpp
            src/gui/qml/login.cpp
            src/gui/qml/loginList.hpp
            src/gui/qml/loginList.cpp
            src/gui/qml/browseData.hpp
            src/gui/qml/browseData.cpp
            src/gui/qml/synchronising.hpp
            src/gui/qml/synchronising.cpp
            src/gui/qml/settings.hpp
            src/gui/qml/settings.cpp
    )

    target_include_directories(reim-pass-gui PRIVATE
        ${CMAKE_SOURCE_DIR}
        ${CMAKE_SOURCE_DIR}/src/gui/qml
    )

    target_link_libraries(reim-pass-gui PRIVATE
        reim-core
        Qt6::Quick
    )

    target_compile_options(reim-pass-gui PRIVATE -Wall -Wextra)

    set_target_properties(reim-pass-gui PROPERTIES
        MACOSX_BUNDLE_BUNDLE_NAME "Reim Pass"
        MACOSX_BUNDLE_GUI_IDENTIFIER "io.github.jaheim6002.reimpass"
        MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION}
        MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
        MACOSX_BUNDLE_ICON_FILE reim-pass.icns
    )

    if(APPLE)
        set(ICON_ICNS ${CMAKE_SOURCE_DIR}/packaging/reim-pass.icns)
        if(EXISTS ${ICON_ICNS})
            set_source_files_properties(${ICON_ICNS} PROPERTIES
                MACOSX_PACKAGE_LOCATION Resources)
            target_sources(reim-pass-gui PRIVATE ${ICON_ICNS})
        endif()
    endif()

    install(TARGETS reim-pass-gui
        RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
        BUNDLE  DESTINATION .
    )

    if(NOT APPLE)
        install(FILES packaging/reim-pass.desktop
                DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
        install(FILES assets/icons/icon.svg
                DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps
                RENAME reim-pass.svg)
    endif()
endif()