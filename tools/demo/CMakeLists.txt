# SPDX-License-Identifier: GPL-3.0-or-later
cmake_minimum_required(VERSION 3.22)
project(demo C CXX)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_AUTOMOC ON)
find_package(Qt6 REQUIRED COMPONENTS Core)
find_package(PkgConfig REQUIRED)
pkg_check_modules(PIPEWIRE REQUIRED IMPORTED_TARGET libpipewire-0.3)
set(P /usr/share/plasma-wayland-protocols)
set(N ${CMAKE_CURRENT_SOURCE_DIR}/../../settings/src)
foreach(x kde-output-device-v2 kde-output-management-v2 kde-output-order-v1)
    add_custom_command(OUTPUT wayland-${x}-client-protocol.h ${x}.c DEPENDS ${P}/${x}.xml
        COMMAND wayland-scanner client-header ${P}/${x}.xml wayland-${x}-client-protocol.h
        COMMAND wayland-scanner private-code ${P}/${x}.xml ${x}.c)
    list(APPEND screens wayland-${x}-client-protocol.h ${x}.c)
endforeach()
foreach(x fake-input zkde-screencast-unstable-v1)
    add_custom_command(OUTPUT ${x}.h ${x}.c DEPENDS ${P}/${x}.xml
        COMMAND wayland-scanner client-header ${P}/${x}.xml ${x}.h
        COMMAND wayland-scanner private-code ${P}/${x}.xml ${x}.c)
endforeach()
add_executable(demo demo.cpp ${N}/screens.cpp ${N}/screens.h ${screens} fake-input.c fake-input.h zkde-screencast-unstable-v1.c zkde-screencast-unstable-v1.h)
target_include_directories(demo PRIVATE ${CMAKE_CURRENT_BINARY_DIR} ${N})
target_link_libraries(demo PRIVATE Qt6::Core PkgConfig::PIPEWIRE wayland-client)
