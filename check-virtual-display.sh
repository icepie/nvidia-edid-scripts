#!/bin/bash
# 检查 NVIDIA 虚拟显示器状态脚本

echo "=== NVIDIA 虚拟显示器状态检查 ==="
echo ""

# 检查内核参数
echo "1. 内核参数检查:"
if grep -q "nvidia-drm.modeset=1" /proc/cmdline; then
    echo "   ✓ nvidia-drm.modeset=1 已启用"
else
    echo "   ✗ nvidia-drm.modeset=1 未启用"
fi
echo ""

# 检查 NVIDIA DRM 模块
echo "2. NVIDIA DRM 模块状态:"
if [ -f /sys/module/nvidia_drm/parameters/modeset ]; then
    modeset_value=$(sudo cat /sys/module/nvidia_drm/parameters/modeset)
    if [ "$modeset_value" = "Y" ]; then
        echo "   ✓ NVIDIA DRM modesetting: 已启用"
    else
        echo "   ✗ NVIDIA DRM modesetting: 未启用 (值: $modeset_value)"
    fi
else
    echo "   ✗ NVIDIA DRM 模块未加载"
fi
echo ""

# 检查 EDID 文件
echo "3. EDID 文件检查:"
if [ -f /lib/firmware/edid/1920x1080.bin ]; then
    size=$(stat -c%s /lib/firmware/edid/1920x1080.bin)
    if [ "$size" -eq 128 ]; then
        echo "   ✓ EDID 文件存在且大小正确 (128 字节)"
    else
        echo "   ✗ EDID 文件大小错误 ($size 字节，应为 128 字节)"
    fi
else
    echo "   ✗ EDID 文件不存在"
fi
echo ""

# 检查 Xorg 配置
echo "4. Xorg 配置检查:"
if [ -f /etc/X11/xorg.conf.d/10-nvidia-dummy.conf ]; then
    echo "   ✓ Xorg 配置文件存在"
else
    echo "   ✗ Xorg 配置文件不存在"
fi
echo ""

# 检查 LightDM 状态
echo "5. LightDM 状态:"
if systemctl is-active --quiet lightdm; then
    echo "   ✓ LightDM 运行中"
else
    echo "   ✗ LightDM 未运行"
fi
echo ""

# 检查虚拟显示器
echo "6. 虚拟显示器状态:"
if [ -n "$DISPLAY" ]; then
    display_output=$(DISPLAY=:0 xrandr 2>/dev/null | grep " connected")
    if [ -n "$display_output" ]; then
        echo "   ✓ 检测到已连接的显示器:"
        echo "$display_output" | sed 's/^/     /'
    else
        echo "   ✗ 未检测到已连接的显示器"
    fi
else
    echo "   ⚠ DISPLAY 环境变量未设置，尝试使用 DISPLAY=:0"
    display_output=$(DISPLAY=:0 xrandr 2>/dev/null | grep " connected")
    if [ -n "$display_output" ]; then
        echo "   ✓ 检测到已连接的显示器:"
        echo "$display_output" | sed 's/^/     /'
    else
        echo "   ✗ 未检测到已连接的显示器"
    fi
fi
echo ""

# 检查 X.Org 日志中的 EDID 信息
echo "7. X.Org EDID 加载状态:"
if [ -f /var/log/Xorg.0.log ]; then
    if sudo grep -q "Dell DUMMY HDMI.*connected" /var/log/Xorg.0.log; then
        echo "   ✓ NVIDIA 驱动成功加载自定义 EDID"
        sudo grep "Dell DUMMY HDMI" /var/log/Xorg.0.log | tail -1 | sed 's/^/     /'
    else
        echo "   ✗ 未找到 EDID 加载记录"
    fi
else
    echo "   ✗ X.Org 日志文件不存在"
fi
echo ""

# GPU 信息
echo "8. GPU 信息:"
if command -v nvidia-smi &> /dev/null; then
    echo "   GPU 型号: $(nvidia-smi --query-gpu=name --format=csv,noheader)"
    echo "   驱动版本: $(nvidia-smi --query-gpu=driver_version --format=csv,noheader)"
else
    echo "   ✗ nvidia-smi 命令不可用"
fi
echo ""

echo "=== 检查完成 ==="
