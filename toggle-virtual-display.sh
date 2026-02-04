#!/bin/bash
# 切换虚拟显示器开关脚本

CONFIG_FILE="/etc/X11/xorg.conf.d/10-nvidia-dummy.conf"
DISABLED_FILE="/etc/X11/xorg.conf.d/10-nvidia-dummy.conf.disabled"

echo "=== NVIDIA 虚拟显示器切换 ==="
echo ""

# 检查当前状态
if [ -f "$CONFIG_FILE" ]; then
    echo "当前状态: 虚拟显示器已启用"
    echo ""
    read -p "是否禁用虚拟显示器? (y/N): " confirm

    if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
        echo "禁用虚拟显示器..."
        sudo mv "$CONFIG_FILE" "$DISABLED_FILE"
        echo "✓ 虚拟显示器已禁用"
        echo ""
        echo "重启 LightDM 以应用更改:"
        echo "  sudo systemctl restart lightdm"
    else
        echo "取消操作"
    fi

elif [ -f "$DISABLED_FILE" ]; then
    echo "当前状态: 虚拟显示器已禁用"
    echo ""
    read -p "是否启用虚拟显示器? (y/N): " confirm

    if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
        echo "启用虚拟显示器..."
        sudo mv "$DISABLED_FILE" "$CONFIG_FILE"
        echo "✓ 虚拟显示器已启用"
        echo ""
        echo "重启 LightDM 以应用更改:"
        echo "  sudo systemctl restart lightdm"
    else
        echo "取消操作"
    fi

else
    echo "✗ 配置文件不存在"
    echo "请先运行初始配置"
    exit 1
fi

echo ""
echo "=== 操作完成 ==="
