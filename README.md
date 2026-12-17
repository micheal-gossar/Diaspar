# Diaspar

C++20 with GCC/G++, CMake and Ninja. GLFW manages the window and input, and
bgfx selects the graphics backend. The app opens a dark window. Press **Esc**
to exit. GLM, EnTT, stb_image, TinyObjLoader and Dear ImGui are available to the app.

## Sublime Text

1. On a new machine, open `Diaspar.sublime-project` via **Project → Open Project**.
   Select **Tools → Build System → Install or Update Diaspar Tools** and run
   **Tools → Build** once.
2. Select **Tools → Build System → Diaspar (GCC)**. After installation, opening
   the `Diaspar` folder directly also works. Keep it first in the sidebar.

| Shortcut | Diaspar action |
| --- | --- |
| **F5** | Build Debug and run after a successful build |
| **Ctrl+Shift+B** | Build Debug only |

Use **Tools → Build With…** to select Release or Clean. The shortcuts apply
when the first folder contains `Diaspar.sublime-project`. Set
`diaspar_build_shortcuts` to `false` in the project settings to disable them.

Debug includes symbols; Release enables optimizations. Executables go to
`build/Debug/` and `build/Release/`. **Clean** clears both configurations
and keeps downloaded dependencies.

### C++ and bgfx snippets

In a C++ file, type a trigger and press **Tab**. Use **Tab** and **Shift+Tab**
to move between editable fields. **Ctrl+Space** after `cpp` or `bgfx` lists
matching completions. Names linked inside a snippet update together.

| Purpose | Triggers |
| --- | --- |
| C++ files and types | `cppmain`, `cppheader`, `cppclass`, `cppstruct`, `cppenum` |
| C++ functions and statements | `cppfn`, `cpptemplate`, `cpplambda`, `cppfor`, `cppprint` (needs `<iostream>`) |
| GLFW and bgfx setup | `bgfxinc`, `bgfxwindow`, `bgfxinit`, `bgfxview`, `bgfxloop`, `bgfxshutdown` |
| Geometry | `bgfxlayout`, `bgfxtriangle`, `bgfxvb`, `bgfxib` |
| Shader resources | `bgfxshaders`, `bgfxprogram`, `bgfxuniform` |
| Drawing and cleanup | `bgfxtransform`, `bgfxdraw`, `bgfxindexed`, `bgfxdestroy` |

For a minimal window, expand `bgfxinc` and `cppmain` at file scope. Inside
`main`, expand `bgfxwindow`, `bgfxinit`, `bgfxview`, `bgfxloop` and `bgfxshutdown`
in order, with shutdown **after** the loop. `bgfxinit` uses the native window
macros defined by this project's CMake target. Keep `Count` for automatic
renderer selection.

To draw a triangle, add `bgfxshaders` after `bgfxinc`. Before the loop use
`bgfxlayout`, `bgfxtriangle`, `bgfxvb`, `bgfxib` and `bgfxprogram`. Inside the
loop put `bgfxindexed` before `bgfx::frame()`. Use `bgfxdestroy` once each for
`ibh`, `vbh` and `program` before `bgfxshutdown`.

After editing `snippets/` or `sublime/`, repeat the install command. It copies
the build, snippets and keymap into `Packages/User/Diaspar/` and the shortcut
context plugin into `Packages/User/diaspar_build.py`.

## Adding files

Every build checks `src/` and `headers/` recursively for new or removed files.
Place `.cpp`, `.cc`, `.cxx` and `.c` files in `src/`. Put `.h`, `.hpp`, `.hh`,
`.hxx` and `.inl` files in `headers/` or alongside their sources. Include paths
are relative to either root, e.g. `#include "graphics/renderer.hpp"`.

Both `stb_image.h` and `tiny_obj_loader.h` have their implementations compiled
once in `cmake/loaders.cpp`. Just include the headers in your code.

## Entity Component System

EnTT 3.16.0 is fetched by CMake and linked to `Diaspar` as the header-only
`EnTT::EnTT` target. Include `<entt/entt.hpp>` and create entities, components,
and views with `entt::registry`. The rendered cube already uses a `Transform`
component stored in a registry:

```cpp
#include <entt/entt.hpp>
#include "ecs/components.hpp"

entt::registry registry;
const entt::entity cube = registry.create();
registry.emplace<diaspar::ecs::Transform>(cube, 0.0f, 0.0f, 0.0f);

for (const entt::entity entity : registry.view<diaspar::ecs::Transform>()) {
    const auto& transform = registry.get<diaspar::ecs::Transform>(entity);
    // Update or render this entity using its components.
}
```

## Graphics and UI

- `src/main.cpp` passes GLFW's native window to bgfx. Use
  `<bgfx/bgfx.h>` for rendering. View 0 draws the scene.
- `cmake/shaders.cmake` embeds the precompiled position/color shaders from
  bgfx's `01-cubes` example. The executable needs no external shader files.
- `cmake/imgui.cmake` builds Dear ImGui from the pinned bgfx distribution with
  its matching renderer and the official GLFW input backend. Include `<imgui.h>`
  for widgets, `<imgui/imgui.h>` for bgfx integration and `<imgui_impl_glfw.h>`
  for GLFW input.

## Setup on another machine

Install CMake 3.24+, Ninja, a C++20-capable GCC/G++ toolchain and graphics
drivers. The first configure downloads pinned dependencies, including bgfx,
bx and bimg, into `build/_deps/` and verifies their SHA-256 hashes.

- **Windows:** Use native Windows CMake and Ninja with MSYS2 UCRT64 GCC
  (`pacman -S mingw-w64-ucrt-x86_64-gcc`).
  Include `C:\msys64\ucrt64\bin` in `PATH` so the compiler and runtime DLLs are
  available. Sublime prefers `%ProgramFiles%\CMake\bin` over MSYS CMake.
  For the same preference in PowerShell, run
  `$env:Path = "$env:ProgramFiles\CMake\bin;$env:Path"`.
- **Debian/Ubuntu:** `sudo apt install build-essential cmake ninja-build pkg-config libgl1-mesa-dev xorg-dev libwayland-dev libxkbcommon-dev`.
  For X11 only, configure with `cmake --preset gcc -DGLFW_BUILD_WAYLAND=OFF`.
- **macOS:** Install Xcode Command Line Tools and `brew install gcc cmake ninja`.
  The preset uses versioned GNU compilers for the application and Apple Clang
  for the Objective-C and Objective-C++ graphics dependencies.

## Terminal

From the project root, with native CMake first on `PATH`:

```sh
cmake --preset gcc
cmake --build --preset debug
cmake --build --preset release
```

Append `--target run` to either build command to launch from the project root.
After the initial configure, the build commands alone pick up new files.
