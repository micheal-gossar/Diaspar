cmake_minimum_required(VERSION 3.24)
project(Diaspar LANGUAGES C CXX)

if(APPLE)
    enable_language(OBJC OBJCXX)
endif()

include(cmake/dependencies.cmake)
include(cmake/imgui.cmake)

file(GLOB_RECURSE sources CONFIGURE_DEPENDS
    src/*.cpp src/*.cc src/*.cxx src/*.c
    src/*.h src/*.hpp src/*.hh src/*.hxx src/*.inl
)
file(GLOB_RECURSE headers CONFIGURE_DEPENDS
    headers/*.h headers/*.hpp headers/*.hh headers/*.hxx headers/*.inl
)
add_executable(Diaspar ${sources} ${headers})
target_compile_features(Diaspar PRIVATE cxx_std_20)
set_target_properties(Diaspar PROPERTIES CXX_EXTENSIONS OFF)
target_compile_definitions(Diaspar PRIVATE GLFW_INCLUDE_NONE)
target_include_directories(Diaspar PRIVATE headers src)
target_link_libraries(Diaspar PRIVATE glfw bgfx bx imgui glm::glm EnTT::EnTT loaders)
include(cmake/shaders.cmake)
if(WIN32)
    target_compile_definitions(Diaspar PRIVATE GLFW_EXPOSE_NATIVE_WIN32 NOMINMAX)
elseif(APPLE)
    target_compile_definitions(Diaspar PRIVATE GLFW_EXPOSE_NATIVE_COCOA)
else()
    target_compile_definitions(Diaspar PRIVATE
        $<$<BOOL:${GLFW_BUILD_X11}>:GLFW_EXPOSE_NATIVE_X11>
        $<$<BOOL:${GLFW_BUILD_WAYLAND}>:GLFW_EXPOSE_NATIVE_WAYLAND>
    )
endif()
if(CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
    target_compile_options(Diaspar PRIVATE -Wall -Wextra -Wpedantic)
endif()

add_custom_target(run
    COMMAND Diaspar
    DEPENDS Diaspar
    WORKING_DIRECTORY "${PROJECT_SOURCE_DIR}"
    USES_TERMINAL
)
