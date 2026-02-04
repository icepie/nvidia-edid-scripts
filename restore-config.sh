#!/bin/bash
# 恢复 NVIDIA EDID 配置脚本

BACKUP_DIR="$HOME/nvidia-edid-backups"

echo "=== NVIDIA EDID 配置恢复 ==="
echo ""

# 检查备份目录
if [ ! -d "$BACKUP_DIR" ]; then
    echo "✗ 备份目录不存在: $BACKUP_DIR"
    exit 1
fi

# 列出可用备份
echo "可用的备份文件:"
backups=($(ls -t "$BACKUP_DIR"/nvidia-edid-config-*.tar.gz 2>/dev/null))

if [ ${#backups[@]} -eq 0 ]; then
    echo "✗ 未找到备份文件"
    exit 1
fi

for i in "${!backups[@]}"; do
    size=$(du -h "${backups[$i]}" | cut -f1)
    date=$(basename "${backups[$i]}" | sed 's/nvidia-edid-config-\(.*\)\.tar\.gz/\1/')
    echo "  [$i] $date ($size)"
done
echo ""

# 选择备份
read -p "请选择要恢复的备份编号 [0-$((${#backups[@]}-1))]: " choice

if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -ge ${#backups[@]} ]; then
    echo "✗ 无效的选择"
    exit 1
fi

BACKUP_FILE="${backups[$choice]}"
echo ""
echo "选择的备份: $(basename "$BACKUP_FILE")"
echo ""

# 显示备份内容
echo "备份内容:"
tar -tzf "$BACKUP_FILE" | sed 's/^/  /'
echo ""

# 确认恢复
read -p "确认恢复此备份? (y/N): " confirm
if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
    echo "取消恢复"
    exit 0
fi

echo ""
echo "开始恢复..."

# 恢复文件
sudo tar -xzf "$BACKUP_FILE" -C / 2>/dev/null

if [ $? -eq 0 ]; then
    echo "✓ 配置文件恢复成功"
    echo ""
    echo "后续步骤:"
    echo "  1. 重新生成 GRUB 配置: sudo grub-mkconfig -o /boot/grub/grub.cfg"
    echo "  2. 重新生成 initramfs: sudo mkinitcpio -P"
    echo "  3. 重启系统: sudo reboot"
else
    echo "✗ 恢复失败"
    exit 1
fi

echo ""
echo "=== 恢复完成 ==="
