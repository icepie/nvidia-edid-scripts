#!/bin/bash
# 备份 NVIDIA EDID 配置脚本

BACKUP_DIR="$HOME/nvidia-edid-backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="$BACKUP_DIR/nvidia-edid-config-$TIMESTAMP.tar.gz"

echo "=== NVIDIA EDID 配置备份 ==="
echo ""

# 创建备份目录
mkdir -p "$BACKUP_DIR"

# 备份文件列表
FILES_TO_BACKUP=(
    "/lib/firmware/edid/1920x1080.bin"
    "/etc/default/grub"
    "/etc/mkinitcpio.conf"
    "/etc/X11/xorg.conf.d/10-nvidia-dummy.conf"
)

# 检查文件是否存在
echo "检查配置文件..."
missing_files=0
for file in "${FILES_TO_BACKUP[@]}"; do
    if [ ! -f "$file" ]; then
        echo "  ✗ 文件不存在: $file"
        missing_files=$((missing_files + 1))
    else
        echo "  ✓ $file"
    fi
done
echo ""

if [ $missing_files -gt 0 ]; then
    echo "警告: $missing_files 个文件不存在，将跳过这些文件"
    echo ""
fi

# 创建备份
echo "创建备份到: $BACKUP_FILE"
sudo tar -czf "$BACKUP_FILE" \
    --ignore-failed-read \
    "${FILES_TO_BACKUP[@]}" \
    2>/dev/null

if [ $? -eq 0 ]; then
    sudo chown $USER:$USER "$BACKUP_FILE"
    echo "✓ 备份创建成功"
    echo ""
    echo "备份信息:"
    echo "  文件: $BACKUP_FILE"
    echo "  大小: $(du -h "$BACKUP_FILE" | cut -f1)"
    echo ""

    # 列出备份内容
    echo "备份内容:"
    tar -tzf "$BACKUP_FILE" | sed 's/^/  /'
    echo ""

    # 显示所有备份
    echo "历史备份:"
    ls -lh "$BACKUP_DIR" | grep "nvidia-edid-config" | awk '{print "  " $9 " (" $5 ")"}'
else
    echo "✗ 备份创建失败"
    exit 1
fi

echo ""
echo "=== 备份完成 ==="
