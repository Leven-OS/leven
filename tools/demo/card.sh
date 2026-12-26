# GPU rendering on the Windows graphics card (WSL); sets env and KWIN. GPU_LABEL picks a card
export GALLIUM_DRIVER=d3d12 MESA_LOADER_DRIVER_OVERRIDE=d3d12 LD_LIBRARY_PATH=/usr/lib/wsl/lib MESA_D3D12_DEFAULT_ADAPTER_NAME=${GPU_LABEL:-NVIDIA}
k=$HOME/.cache/kwin-card; mkdir -p "$k"; gpu_source=$(dirname "${BASH_SOURCE[0]}")/card.c
# Own copy: the system KWin has special privileges and would not load the preload
[ /usr/bin/kwin_wayland -nt "$k/kwin_wayland" ] && { cp /usr/bin/kwin_wayland "$k/fresh$$" && mv "$k/fresh$$" "$k/kwin_wayland" && touch "$k/kwin_wayland"; }
[ "$gpu_source" -nt "$k/card.so" ] && { gcc -O2 -shared -fPIC -o "$k/card$$" "$gpu_source" -ldl && mv "$k/card$$" "$k/card.so"; }
# The window placement outline fails on the GPU, keep Qt Quick on the CPU
KWIN=(env QT_QUICK_BACKEND=software LD_PRELOAD="$k/card.so" "$k/kwin_wayland")
