include(FetchContent)

set(GLFW_BUILD_DOCS OFF CACHE BOOL "")
set(GLFW_BUILD_TESTS OFF CACHE BOOL "")
set(GLFW_BUILD_EXAMPLES OFF CACHE BOOL "")
set(GLFW_INSTALL OFF CACHE BOOL "")
FetchContent_Declare(glfw
    URL https://codeload.github.com/glfw/glfw/tar.gz/refs/tags/3.4
    URL_HASH SHA256=c038d34200234d071fae9345bc455e4a8f2f544ab60150765d7704e08f3dac01
)

# Match the bx, bimg and bgfx revisions in bgfx.cmake v1.176.9687-626.
FetchContent_Declare(bx
    URL https://codeload.github.com/bkaradzic/bx/tar.gz/e5f362d7b0f3b2290aca95e29b5c2757d143488b
    URL_HASH SHA256=40dfae54433643ba35e020c76f26bc72156b37db0adf09450cbab4c099984a6a
)
FetchContent_Declare(bimg
    URL https://codeload.github.com/bkaradzic/bimg/tar.gz/8ac8ecf85671fb4923bf8e4ca53c1af38563298a
    URL_HASH SHA256=9b294fc76ca5adef5cadb72bc3a8a1b58d333735a2dfd79ef8ff3ec29978e8d6
)
FetchContent_Declare(bgfx
    URL https://codeload.github.com/bkaradzic/bgfx/tar.gz/d9600d6b14925d99119b20cbdece948405895318
    URL_HASH SHA256=86dc7f818de68da79e86267ba705bc6345adcb01fc932ce349a37ac7daa0f94a
)
set(BGFX_BUILD_TOOLS OFF CACHE BOOL "")
set(BGFX_BUILD_EXAMPLES OFF CACHE BOOL "")
set(BGFX_INSTALL OFF CACHE BOOL "")
set(BGFX_CONFIG_VIDEO OFF CACHE BOOL "")
set(BX_AMALGAMATED ON CACHE BOOL "")
FetchContent_Declare(bgfx_cmake
    URL https://codeload.github.com/bkaradzic/bgfx.cmake/tar.gz/a70ed301fbe8be84e34f9f19b8cc3750ccaf70f6
    URL_HASH SHA256=41529b0111ccace9233e139acc2aa9a4462326aea63741d95d763d41c1b44b63
)

set(GLM_BUILD_LIBRARY OFF CACHE BOOL "")
FetchContent_Declare(glm
    URL https://codeload.github.com/g-truc/glm/tar.gz/refs/tags/1.0.1
    URL_HASH SHA256=9f3174561fd26904b23f0db5e560971cbf9b3cbda0b280f04d5c379d03bf234c
)

set(ENTT_BUILD_TESTING OFF CACHE BOOL "")
set(ENTT_BUILD_TESTBED OFF CACHE BOOL "")
set(ENTT_BUILD_DOCS OFF CACHE BOOL "")
set(ENTT_INSTALL OFF CACHE BOOL "")
FetchContent_Declare(entt
    URL https://codeload.github.com/skypjack/entt/tar.gz/refs/tags/v3.16.0
    URL_HASH SHA256=7d7b4037b737992342049ffab14f22fa10243e01664f8c3a0657aa247ac52f71
)

FetchContent_Declare(stb
    URL https://raw.githubusercontent.com/nothings/stb/f0569113c93ad095470c54bf34a17b36646bbbb5/stb_image.h
    URL_HASH SHA256=594c2fe35d49488b4382dbfaec8f98366defca819d916ac95becf3e75f4200b3
    DOWNLOAD_NO_EXTRACT TRUE
)
FetchContent_Declare(tinyobjloader
    URL https://raw.githubusercontent.com/tinyobjloader/tinyobjloader/v2.0.0rc13/tiny_obj_loader.h
    URL_HASH SHA256=a55a0933a29caa0e9e84ef62a45cbe8cb25dd0e17bc2850c591c6b06f95d5ebe
    DOWNLOAD_NO_EXTRACT TRUE
)

# GLM 1.0.1 still requests pre-3.10 policies, deprecated by CMake 4.
set(CMAKE_POLICY_VERSION_MINIMUM 3.10)
FetchContent_MakeAvailable(glfw glm entt stb tinyobjloader)
set(BGFX_WITH_WAYLAND "${GLFW_BUILD_WAYLAND}" CACHE BOOL "Enable bgfx Wayland support" FORCE)
FetchContent_MakeAvailable(bgfx_cmake)
FetchContent_GetProperties(bgfx)
set_target_properties(bimg_encode bimg_decode PROPERTIES EXCLUDE_FROM_ALL TRUE)

if(APPLE)
    # bgfx.cmake uses Apple's -ObjC++ flag. Keep the app on GNU C++ and
    # compile only the third-party graphics stack as Objective-C++.
    foreach(lib bx bimg bgfx)
        get_target_property(files ${lib} SOURCES)
        list(FILTER files INCLUDE REGEX "\\.cpp$")
        set_source_files_properties(${files} TARGET_DIRECTORY ${lib} PROPERTIES LANGUAGE OBJCXX)
        set_target_properties(${lib} PROPERTIES OBJCXX_STANDARD 20)
    endforeach()
    target_link_libraries(bgfx PUBLIC c++ objc)
endif()

add_library(loaders STATIC cmake/loaders.cpp)
target_compile_features(loaders PUBLIC cxx_std_17)
target_include_directories(loaders SYSTEM PUBLIC "${stb_SOURCE_DIR}" "${tinyobjloader_SOURCE_DIR}")
