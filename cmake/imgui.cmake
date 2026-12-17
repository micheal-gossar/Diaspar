# Use bgfx's matching Dear ImGui core and renderer, plus the official GLFW
# platform backend from Dear ImGui v1.93.1-docking.
set(imgui_dir "${bgfx_SOURCE_DIR}/3rdparty/dear-imgui")
set(backend_url https://raw.githubusercontent.com/ocornut/imgui/144727fad6ded3055d388dadc4072c9c25ee1891/backends)
FetchContent_Declare(imgui_glfw_cpp
    URL ${backend_url}/imgui_impl_glfw.cpp
    URL_HASH SHA256=7417aa5759914aad0bf63eb13cafce962821ba5ecfbf8fcba7630475427bf643
    DOWNLOAD_NO_EXTRACT TRUE
)
FetchContent_Declare(imgui_glfw_h
    URL ${backend_url}/imgui_impl_glfw.h
    URL_HASH SHA256=8a78ac98dc05f8b71ef817118d984537b4ef5cd570a84ab9ad99eed221dfe937
    DOWNLOAD_NO_EXTRACT TRUE
)
FetchContent_MakeAvailable(imgui_glfw_cpp imgui_glfw_h)

add_library(imgui STATIC
    ${imgui_dir}/imgui.cpp
    ${imgui_dir}/imgui_draw.cpp
    ${imgui_dir}/imgui_tables.cpp
    ${imgui_dir}/imgui_widgets.cpp
    ${imgui_dir}/imgui_demo.cpp
    ${bgfx_SOURCE_DIR}/examples/common/imgui/imgui.cpp
    ${imgui_glfw_cpp_SOURCE_DIR}/imgui_impl_glfw.cpp
)
target_compile_features(imgui PUBLIC cxx_std_20)
target_compile_definitions(imgui PRIVATE GLFW_INCLUDE_NONE)
target_include_directories(imgui SYSTEM PUBLIC
    ${imgui_dir}
    ${imgui_glfw_h_SOURCE_DIR}
    ${bgfx_SOURCE_DIR}/3rdparty
    ${bgfx_SOURCE_DIR}/examples/common
)
target_link_libraries(imgui PUBLIC bgfx bx PRIVATE bimg glfw)
