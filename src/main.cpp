#include <bgfx/bgfx.h>
#include <bgfx/embedded_shader.h>
#include <GLFW/glfw3.h>
#include <GLFW/glfw3native.h>
#include <bx/math.h>
#include <entt/entt.hpp>
#include <string>
#include "ecs/components.hpp"
#include "Math/Vectors.h"
#include "triangle_shaders.hpp"


struct WindowInfo {
    short int windowWidth = 1200;
    short int windowHeight = 720;
    std::string windowName = "Dispair";
};

static const bgfx::EmbeddedShader embeddedShaders[] = {
    BGFX_EMBEDDED_SHADER(vs_cubes),
    BGFX_EMBEDDED_SHADER(fs_cubes),
    BGFX_EMBEDDED_SHADER_END()
};

int main(void) {
    const WindowInfo info;
    if (!glfwInit()) return 1;
    glfwWindowHint(GLFW_CLIENT_API, GLFW_NO_API);
    GLFWwindow* window = glfwCreateWindow(
        info.windowWidth, info.windowHeight, info.windowName.c_str(), nullptr, nullptr);
    if (!window) {
        glfwTerminate();
        return 1;
    }

    // Let bgfx select the graphics API for the native GLFW window.
    bgfx::Init bgfxInit;
    bgfxInit.type = bgfx::RendererType::Count;
    bgfxInit.reset = BGFX_RESET_VSYNC;
#if defined(GLFW_EXPOSE_NATIVE_WIN32)
    bgfxInit.swapChain.nwh = glfwGetWin32Window(window);
#elif defined(GLFW_EXPOSE_NATIVE_COCOA)
    bgfxInit.swapChain.nwh = glfwGetCocoaWindow(window);
#endif
#if defined(GLFW_EXPOSE_NATIVE_WAYLAND)
    if (glfwGetPlatform() == GLFW_PLATFORM_WAYLAND) {
        bgfxInit.platformData.type = bgfx::NativeWindowHandleType::Wayland;
        bgfxInit.swapChain.ndt = glfwGetWaylandDisplay();
        bgfxInit.swapChain.nwh = glfwGetWaylandWindow(window);
    }
#endif
#if defined(GLFW_EXPOSE_NATIVE_X11)
    if (glfwGetPlatform() == GLFW_PLATFORM_X11) {
        bgfxInit.swapChain.ndt = glfwGetX11Display();
        bgfxInit.swapChain.nwh = reinterpret_cast<void*>(glfwGetX11Window(window));
    }
#endif
    int width, height;
    glfwGetFramebufferSize(window, &width, &height);
    bgfxInit.swapChain.width = width > 0 ? width : 1;
    bgfxInit.swapChain.height = height > 0 ? height : 1;
    if (!bgfxInit.swapChain.nwh || !bgfx::init(bgfxInit)) {
        glfwDestroyWindow(window);
        glfwTerminate();
        return 1;
    }

    bgfx::VertexLayout pvcDecl;
    pvcDecl.begin()
        .add(bgfx::Attrib::Position, 3, bgfx::AttribType::Float)
        .add(bgfx::Attrib::Color0, 4, bgfx::AttribType::Uint8, true)
        .end();

    const bgfx::VertexBufferHandle vbh =
        bgfx::createVertexBuffer(bgfx::makeRef(cubeVertices, sizeof(cubeVertices)), pvcDecl);
    const bgfx::IndexBufferHandle ibh =
        bgfx::createIndexBuffer(bgfx::makeRef(cubeTriList, sizeof(cubeTriList)));
    const bgfx::RendererType::Enum renderer = bgfx::getRendererType();
    const bgfx::ShaderHandle vsh = bgfx::createEmbeddedShader(embeddedShaders, renderer, "vs_cubes");
    const bgfx::ShaderHandle fsh = bgfx::createEmbeddedShader(embeddedShaders, renderer, "fs_cubes");
    const bgfx::ProgramHandle program = bgfx::createProgram(vsh, fsh, true);

    entt::registry registry;
    const entt::entity cube = registry.create();
    registry.emplace<diaspar::ecs::Transform>(cube, 0.0f, 0.0f, 0.0f);

    bgfx::setViewClear(0, BGFX_CLEAR_COLOR | BGFX_CLEAR_DEPTH, 0x443355FF, 1.0f, 0);
    while (!glfwWindowShouldClose(window) && glfwGetKey(window, GLFW_KEY_ESCAPE) != GLFW_PRESS) {
        glfwPollEvents();
        glfwGetFramebufferSize(window, &width, &height);
        if (width <= 0 || height <= 0) {
            glfwWaitEvents();
            continue;
        }
        if (bgfxInit.swapChain.width != unsigned(width) || bgfxInit.swapChain.height != unsigned(height)) {
            bgfxInit.swapChain.width = width;
            bgfxInit.swapChain.height = height;
            bgfx::reset(bgfxInit.reset, &bgfxInit.swapChain);
        }

        const bx::Vec3 at = {0.0f, 0.0f, 0.0f};
        const bx::Vec3 eye = {5.0f, 4.0f, -5.0f};

        float view[16];
        bx::mtxLookAt(view, eye, at);
        float proj[16];
        bx::mtxProj(proj, 60.0f, float(width) / float(height), 0.1f, 100.0f, bgfx::getCaps()->homogeneousDepth);
        bgfx::setViewTransform(0, view, proj);
        bgfx::setViewRect(0, 0, 0, bgfx::BackbufferRatio::Equal);
        bgfx::touch(0);
        for (const entt::entity entity : registry.view<diaspar::ecs::Transform>()) {
            const auto& transform = registry.get<diaspar::ecs::Transform>(entity);
            float model[16];
            bx::mtxTranslate(model, transform.x, transform.y, transform.z);
            bgfx::setTransform(model);
            bgfx::setVertexBuffer(0, vbh);
            bgfx::setIndexBuffer(ibh);
            bgfx::setState(BGFX_STATE_WRITE_RGB | BGFX_STATE_WRITE_A | BGFX_STATE_WRITE_Z
                | BGFX_STATE_DEPTH_TEST_LESS | BGFX_STATE_CULL_CW | BGFX_STATE_MSAA);
            bgfx::submit(0, program);
        }
        bgfx::frame();
    }
    bgfx::destroy(ibh);
    bgfx::destroy(vbh);
    bgfx::destroy(program);
    bgfx::shutdown();
    glfwDestroyWindow(window);
    glfwTerminate();
    return 0;
}
