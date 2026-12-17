# Apple's unversioned gcc and g++ commands point to Clang.
if(CMAKE_HOST_APPLE)
    find_program(CMAKE_C_COMPILER NAMES gcc-16 gcc-15 gcc-14 gcc-13 gcc-12 REQUIRED)
    find_program(CMAKE_CXX_COMPILER NAMES g++-16 g++-15 g++-14 g++-13 g++-12 REQUIRED)
    # Native Cocoa and Metal sources use Apple's Objective-C toolchain.
    set(CMAKE_OBJC_COMPILER /usr/bin/clang)
    set(CMAKE_OBJCXX_COMPILER /usr/bin/clang++)
else()
    set(CMAKE_C_COMPILER gcc)
    set(CMAKE_CXX_COMPILER g++)
endif()
