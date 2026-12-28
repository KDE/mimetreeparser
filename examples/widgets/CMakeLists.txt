# SPDX-FileCopyrightText: 2023 Carl Schwan <carl.schwan@gnupg.com>
# SPDX-License-Identifier: BSD-3-Clause

add_executable(mimetreeparser-widgets main.cpp)

target_link_libraries(
    mimetreeparser-widgets
    PUBLIC
        Qt::Widgets
        KPim6::MimeTreeParserWidgets
        KF6::I18n
)
