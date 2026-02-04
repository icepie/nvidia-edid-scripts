# NVIDIA EDID 虚拟显示器 - 快速参考

## 一键命令

### 状态检查
```bash
cd ~/nvidia-edid-scripts && ./check-virtual-display.sh
```

### 查看虚拟显示器
```bash
DISPLAY=:0 xrandr | grep connected
```

### 查看 GPU 状态
```bash
nvidia-smi
```

### 重启显示管理器
```bash
sudo systemctl restart lightdm
```

### 查看 X.Org 日志
```bash
sudo tail -50 /var/log/Xorg.0.log
```

---

## 关键文件位置

| 文件 | 路径 | 用途 |
|------|------|------|
| EDID 固件 | `/lib/firmware/edid/1920x1080.bin` | 虚拟显示器定义 |
| GRUB 配置 | `/etc/default/grub` | 内核参数 |
| Xorg 配置 | `/etc/X11/xorg.conf.d/10-nvidia-dummy.conf` | X 服务器配置 |
| initramfs 配置 | `/etc/mkinitcpio.conf` | 早期启动配置 |
| X.Org 日志 | `/var/log/Xorg.0.log` | 显示服务器日志 |

---

## 故障排查速查

| 症状 | 可能原因 | 解决方案 |
|------|----------|----------|
| LightDM 启动失败 | Xorg 配置错误 | `sudo mv /etc/X11/xorg.conf.d/10-nvidia-dummy.conf{,.disabled}` |
| xrandr 显示 disconnected | BusID 错误 | 检查 `lspci` 输出，修改 Xorg 配置 |
| 黑屏无法登录 | 显示配置冲突 | SSH 连接，查看 `/var/log/Xorg.0.log` |
| 重启后配置失效 | GRUB 未更新 | `sudo grub-mkconfig -o /boot/grub/grub.cfg` |
| EDID 加载失败 | 文件大小错误 | 确保 EDID 文件正好 128 字节 |

---

## 配置修改后必做

```bash
# 1. 修改 GRUB 配置后
sudo grub-mkconfig -o /boot/grub/grub.cfg

# 2. 修改 mkinitcpio.conf 后
sudo mkinitcpio -P

# 3. 修改 Xorg 配置后
sudo systemctl restart lightdm

# 4. 修改 EDID 文件后
sudo mkinitcpio -P && sudo reboot
```

---

## 内核参数

当前配置:
```
nvidia-drm.modeset=1
```

验证:
```bash
cat /proc/cmdline | grep nvidia-drm.modeset
```

---

## Xorg 关键配置

```
Section "Device"
    BusID          "PCI:11:0:0"              # GPU PCI 地址
    Option         "ConnectedMonitor" "DFP"  # 强制连接显示器
    Option         "CustomEDID" "DFP-0:/lib/firmware/edid/1920x1080.bin"
    Option         "MetaModes" "DFP-0: 1920x1080 +0+0"
EndSection
```

---

## 备份与恢复

### 快速备份
```bash
cd ~/nvidia-edid-scripts && ./backup-config.sh
```

### 快速恢复
```bash
cd ~/nvidia-edid-scripts && ./restore-config.sh
```

### 手动备份
```bash
sudo tar -czf ~/nvidia-edid-backup-$(date +%Y%m%d).tar.gz \
    /lib/firmware/edid/1920x1080.bin \
    /etc/default/grub \
    /etc/mkinitcpio.conf \
    /etc/X11/xorg.conf.d/10-nvidia-dummy.conf
```

---

## 远程操作

### SSH 连接
```bash
ssh 192.168.0.74
```

### 远程检查状态
```bash
ssh 192.168.0.74 "DISPLAY=:0 xrandr | grep connected"
```

### 远程重启显示管理器
```bash
ssh 192.168.0.74 "echo 'PASSWORD' | sudo -S systemctl restart lightdm"
```

---

## 性能监控

### GPU 使用率
```bash
nvidia-smi -l 1  # 每秒刷新
```

### 显示帧率
```bash
DISPLAY=:0 glxgears  # 测试 OpenGL
```

### 编码性能
```bash
nvidia-smi dmon -s u  # 监控编码器使用率
```

---

## 串流相关

### Sunshine 配置
- 确保虚拟显示器分辨率匹配客户端
- 使用 NVENC 硬件编码
- 配置文件: `~/.config/sunshine/sunshine.conf`

### Parsec 配置
- 自动检测虚拟显示器
- 推荐使用 H.265 编码
- 配置文件: `~/.parsec/config.txt`

### Moonlight 客户端
- 支持 1080p@60fps
- 使用 NVIDIA GameStream 协议
- 需要配对主机

---

## 常用分辨率 EDID

| 分辨率 | 刷新率 | 用途 |
|--------|--------|------|
| 1920x1080 | 60Hz | 标准串流 |
| 2560x1440 | 60Hz | 高清串流 |
| 3840x2160 | 60Hz | 4K 串流 |
| 1920x1080 | 120Hz | 高帧率游戏 |

---

## 紧急恢复

### 方法 1: 禁用 Xorg 配置
```bash
sudo mv /etc/X11/xorg.conf.d/10-nvidia-dummy.conf{,.disabled}
sudo systemctl restart lightdm
```

### 方法 2: 使用备份配置
```bash
sudo mv /etc/X11/xorg.conf.backup /etc/X11/xorg.conf
sudo systemctl restart lightdm
```

### 方法 3: 启动到文本模式
在 GRUB 启动时添加:
```
systemd.unit=multi-user.target
```

---

## 支持的串流软件

| 软件 | 协议 | 硬件编码 | 推荐度 |
|------|------|----------|--------|
| Sunshine | 自定义 | NVENC | ⭐⭐⭐⭐⭐ |
| Parsec | 专有 | NVENC | ⭐⭐⭐⭐⭐ |
| Moonlight | GameStream | NVENC | ⭐⭐⭐⭐ |
| Steam Link | Steam | NVENC | ⭐⭐⭐⭐ |
| NoMachine | NX | 软件 | ⭐⭐⭐ |

---

## 更多信息

- 完整文档: `~/NVIDIA_EDID_虚拟显示器配置文档.md`
- 脚本说明: `~/nvidia-edid-scripts/README.md`
- NVIDIA 文档: https://download.nvidia.com/XFree86/Linux-x86_64/590.48.01/README/

---

**版本**: 1.0
**更新**: 2026-02-04
