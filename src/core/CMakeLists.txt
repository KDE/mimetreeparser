# SPDX-FileCopyrightText: 2023 Carl Schwan <carl.schwan@gnupg.com>
# SPDX-License-Identifier: BSD-3-Clause

ecm_setup_version(PROJECT
    VARIABLE_PREFIX MIMETREEPARSER_CORE
    VERSION_HEADER "${CMAKE_CURRENT_BINARY_DIR}/mimetreeparser_core_version.h"
    PACKAGE_VERSION_FILE "${CMAKE_CURRENT_BINARY_DIR}/KPim6MimeTreeParserCoreConfigVersion.cmake"
    SOVERSION ${PROJECT_SOVERSION}
)

# public dynamic library

add_library(KPim6MimeTreeParserCore)
add_library(KPim6::MimeTreeParserCore ALIAS KPim6MimeTreeParserCore)

ecm_qt_declare_logging_category(KPim6MimeTreeParserCore
    HEADER mimetreeparser_core_debug.h
    IDENTIFIER MIMETREEPARSER_CORE_LOG
    CATEGORY_NAME org.kde.pim.mimetreeparser.core
    DESCRIPTION "mimetreeparser (pim lib)"
    EXPORT MIMETREEPARSERNG
)

target_sources(
    KPim6MimeTreeParserCore
    PRIVATE
        errors.h
        attachmentmodel.h
        bodypartformatter.h
        bodypartformatterbasefactory.h
        bodypartformatterbasefactory_p.h
        cryptohelper.h
        enums.h
        fileopener.h
        htmlutils.h
        messageparser.h
        messagepart.h
        objecttreeparser.h
        partmetadata.h
        partmodel.h
        urlhandler.h
        utils.h
        attachmentmodel.cpp
        bodypartformatter.cpp
        bodypartformatter_impl.cpp
        bodypartformatterbasefactory.cpp
        cryptohelper.cpp
        fileopener.cpp
        htmlutils.cpp
        messageparser.cpp
        messagepart.cpp
        objecttreeparser.cpp
        partmodel.cpp
        urlhandler.cpp
        utils.cpp
)

if(COMPILE_WITH_UNITY_CMAKE_SUPPORT)
    set_target_properties(
        KPim6MimeTreeParserCore
        PROPERTIES
            UNITY_BUILD
                ON
    )
endif()
ecm_generate_export_header(KPim6MimeTreeParserCore
    BASE_NAME mimetreeparser_core
    VERSION ${MIMETREEPARSER_CORE_VERSION}
    DEPRECATED_BASE_VERSION 0
    USE_VERSION_HEADER
)

target_include_directories(
    KPim6MimeTreeParserCore
    INTERFACE
        "$<INSTALL_INTERFACE:${KDE_INSTALL_INCLUDEDIR}/KPim6/MimeTreeParserCore>"
)

target_link_libraries(
    KPim6MimeTreeParserCore
    PUBLIC
        KF6::Mime
        KPim6::Libkleo
        Gpgmepp
        Qt::Gui
    PRIVATE
        KPim6::Mbox
        KF6::I18n
)

set_target_properties(
    KPim6MimeTreeParserCore
    PROPERTIES
        VERSION
            ${MIMETREEPARSERNG_VERSION}
        SOVERSION
            ${MIMETREEPARSERNG_SOVERSION}
        EXPORT_NAME
            MimeTreeParserCore
)

ecm_generate_pri_file(BASE_NAME MimeTreeParserCore
    LIB_NAME KPim6MimeTreeParserCore
    DEPS "MimeTreeParserCore"
    FILENAME_VAR PRI_FILENAME
)

install(FILES ${PRI_FILENAME} DESTINATION ${ECM_MKSPECS_INSTALL_DIR})

install(TARGETS KPim6MimeTreeParserCore EXPORT KPim6MimeTreeParserCoreTargets ${KDE_INSTALL_TARGETS_DEFAULT_ARGS})

ecm_generate_headers(MimeTreeParserCore_CamelCase_HEADERS
    HEADER_NAMES
        AttachmentModel
        CryptoHelper
        Errors
        FileOpener
        MessageParser
        MessagePart
        ObjectTreeParser
        PartModel
        PartMetaData
        Enums
        UrlHandler
    REQUIRED_HEADERS MimeTreeParserCore_HEADERS
    PREFIX MimeTreeParserCore
)

install(
    FILES
        ${MimeTreeParserCore_CamelCase_HEADERS}
    DESTINATION ${KDE_INSTALL_INCLUDEDIR}/KPim6/MimeTreeParserCore/MimeTreeParserCore
    COMPONENT Devel
)
install(
    FILES
        ${CMAKE_CURRENT_BINARY_DIR}/mimetreeparser_core_export.h
        ${MimeTreeParserCore_HEADERS}
    DESTINATION ${KDE_INSTALL_INCLUDEDIR}/KPim6/MimeTreeParserCore/mimetreeparsercore
    COMPONENT Devel
)

########### CMake Config Files ###########
set(CMAKECONFIG_INSTALL_DIR "${KDE_INSTALL_CMAKEPACKAGEDIR}/KPim6MimeTreeParserCore")

configure_package_config_file(
    "${CMAKE_CURRENT_SOURCE_DIR}/KPimMimeTreeParserCoreConfig.cmake.in"
    "${CMAKE_CURRENT_BINARY_DIR}/KPim6MimeTreeParserCoreConfig.cmake"
    INSTALL_DESTINATION ${CMAKECONFIG_INSTALL_DIR}
)

install(
    FILES
        "${CMAKE_CURRENT_BINARY_DIR}/KPim6MimeTreeParserCoreConfig.cmake"
        "${CMAKE_CURRENT_BINARY_DIR}/KPim6MimeTreeParserCoreConfigVersion.cmake"
    DESTINATION "${CMAKECONFIG_INSTALL_DIR}"
    COMPONENT Devel
)

install(
    EXPORT KPim6MimeTreeParserCoreTargets
    DESTINATION "${CMAKECONFIG_INSTALL_DIR}"
    FILE KPim6MimeTreeParserCoreTargets.cmake
    NAMESPACE KPim6::
)

install(
    FILES
        ${CMAKE_CURRENT_BINARY_DIR}/mimetreeparser_core_version.h
    DESTINATION ${KDE_INSTALL_INCLUDEDIR}/KPim6/MimeTreeParserCore
    COMPONENT Devel
)
ecm_generate_qdoc(KPim6MimeTreeParserCore mimetreeparsercore.qdocconf
    HEADERS
        ${MimeTreeParserCore_HEADERS}
        mimetreeparsercore_qdocmoduleheader.h
)

ecm_add_installed_library_check(KPim6MimeTreeParserCore
    PACKAGE_NAME "KPim6MimeTreeParserCore"
    PACKAGE_VERSION ${MIMETREEPARSER_CORE_VERSION}
    PACKAGE_TARGET_NAMESPACE "KPim6::"
)

ecm_installed_library_check_include_strings(KPim6MimeTreeParserCore
    HEADERS
    ${MimeTreeParserCore_HEADERS}
    PREFIX mimetreeparsercore
)

ecm_installed_library_check_include_strings(KPim6MimeTreeParserCore
    HEADERS
    ${MimeTreeParserCore_CamelCase_HEADERS}
    PREFIX MimeTreeParserCore
)

ecm_installed_library_check_version_preprocessor_macros(KPim6MimeTreeParserCore
    PREFIX MIMETREEPARSER_CORE
    VERSION ${MIMETREEPARSER_CORE_VERSION}
)
