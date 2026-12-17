cmake_minimum_required(VERSION 3.24)
if(NOT IS_DIRECTORY "${PACKAGES}/User")
    message(FATAL_ERROR "Pass Sublime's Packages directory via -DPACKAGES=...")
endif()
set(root "${CMAKE_CURRENT_LIST_DIR}/..")
file(COPY "${root}/snippets/" DESTINATION "${PACKAGES}/User/Diaspar")
# Sublime discovers Python plugins at the top level of a package.
file(COPY "${root}/sublime/diaspar_build.py" DESTINATION "${PACKAGES}/User")
message(STATUS "Installed Diaspar builds, shortcuts and snippets in ${PACKAGES}/User")
