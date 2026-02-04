# Sunshine 串流服务器配置指南

## 概述

Sunshine 是一个开源的游戏串流服务器，支持 NVIDIA NVENC 硬件编码，与 Moonlight 客户端配合使用。

## 安装 Sunshine

### Arch Linux
```bash
# 从 AUR 安装
yay -S sunshine

# 或使用 paru
paru -S sunshine
```

### 手动安装
```bash
# 下载最新版本
wget https://github.com/LizardByte/Sunshine/releases/latest/download/sunshine-linux.AppImage

# 添加执行权限
chmod +x sunshine-linux.AppImage

# 运行
./sunshine-linux.AppImage
```

---

## 基础配置

### 1. 启动 Sunshine
```bash
# 前台运行
sunshine

# 后台运行
sunshine &

# 使用 systemd (推荐)
systemctl --user enable sunshine
systemctl --user start sunshine
```

### 2. Web 界面配置
访问: `https://localhost:47990`

默认用户名/密码: `admin` / `admin`

---

## 配置文件

### 配置文件位置
```
~/.config/sunshine/sunshine.conf
```

### 推荐配置

创建/编辑 `~/.config/sunshine/sunshine.conf`:

```ini
# 显示设置
output_name = HDMI-0

# 编码设置
encoder = nvenc
sw_preset = p7
nv_preset = p7
nv_rc = cbr

# 视频设置
fps = [10, 30, 60, 90, 120]
resolutions = [
    352x240,
    480x360,
    858x480,
    1280x720,
    1920x1080,
    2560x1440,
    3840x2160
]

# 比特率设置 (Mbps)
bitrate = 20000

# 音频设置
audio_sink = auto
virtual_sink = sunshine-sink

# 网络设置
port = 47989
pkey = /home/icepie/.config/sunshine/credentials/cakey.pem
cert = /home/icepie/.config/sunshine/credentials/cacert.pem

# 性能设置
min_threads = 2

# 日志设置
min_log_level = info
log_path = /home/icepie/.config/sunshine/sunshine.log
```

---

## NVENC 优化配置

### 高质量配置 (推荐)
```ini
encoder = nvenc
nv_preset = p7          # 最高质量预设
nv_rc = vbr_hq          # 可变比特率高质量
nv_coder = cabac        # 使用 CABAC 熵编码
bitrate = 30000         # 30 Mbps
```

### 低延迟配置
```ini
encoder = nvenc
nv_preset = p1          # 最低延迟预设
nv_rc = cbr             # 恒定比特率
nv_coder = cavlc        # 使用 CAVLC 熵编码
bitrate = 20000         # 20 Mbps
```

### 平衡配置
```ini
encoder = nvenc
nv_preset = p4          # 平衡预设
nv_rc = vbr             # 可变比特率
bitrate = 25000         # 25 Mbps
```

---

## 应用配置

### 配置文件位置
```
~/.config/sunshine/apps.json
```

### 示例配置

```json
{
  "env": {
    "PATH": "$(PATH):$(HOME)/.local/bin"
  },
  "apps": [
    {
      "name": "Desktop",
      "output": "HDMI-0",
      "cmd": "",
      "exclude-global-prep-cmd": "false",
      "elevated": "false",
      "auto-detach": "true",
      "wait-all": "true",
      "exit-timeout": "5",
      "image-path": "desktop.png"
    },
    {
      "name": "Steam Big Picture",
      "output": "HDMI-0",
      "cmd": "steam -bigpicture",
      "exclude-global-prep-cmd": "false",
      "elevated": "false",
      "auto-detach": "true",
      "image-path": "steam.png"
    },
    {
      "name": "Firefox",
      "output": "HDMI-0",
      "cmd": "firefox",
      "exclude-global-prep-cmd": "false",
      "elevated": "false",
      "auto-detach": "true",
      "image-path": "firefox.png"
    }
  ]
}
```

---

## 音频配置

### 创建虚拟音频设备

编辑 `/etc/pulse/default.pa` 或 `~/.config/pulse/default.pa`:

```bash
# 加载虚拟音频设备
load-module module-null-sink sink_name=sunshine-sink sink_properties=device.description="Sunshine-Virtual-Sink"

# 设置为默认输出
set-default-sink sunshine-sink
```

重启 PulseAudio:
```bash
pulseaudio -k
pulseaudio --start
```

### 使用 PipeWire (推荐)

创建 `~/.config/pipewire/pipewire.conf.d/sunshine.conf`:

```
context.modules = [
    {
        name = libpipewire-module-loopback
        args = {
            node.description = "Sunshine Virtual Sink"
            capture.props = {
                node.name = "sunshine-sink"
                media.class = "Audio/Sink"
            }
            playback.props = {
                node.name = "sunshine-playback"
                media.class = "Audio/Source"
            }
        }
    }
]
```

重启 PipeWire:
```bash
systemctl --user restart pipewire
```

---

## 防火墙配置

### firewalld
```bash
sudo firewall-cmd --permanent --add-port=47984-47990/tcp
sudo firewall-cmd --permanent --add-port=48010/tcp
sudo firewall-cmd --permanent --add-port=47998-48000/udp
sudo firewall-cmd --reload
```

### ufw
```bash
sudo ufw allow 47984:47990/tcp
sudo ufw allow 48010/tcp
sudo ufw allow 47998:48000/udp
```

### iptables
```bash
sudo iptables -A INPUT -p tcp --dport 47984:47990 -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 48010 -j ACCEPT
sudo iptables -A INPUT -p udp --dport 47998:48000 -j ACCEPT
```

---

## Systemd 服务配置

### 创建用户服务

创建 `~/.config/systemd/user/sunshine.service`:

```ini
[Unit]
Description=Sunshine Game Streaming Server
After=graphical-session.target

[Service]
Type=simple
ExecStart=/usr/bin/sunshine
Restart=on-failure
RestartSec=5s

[Install]
WantedBy=default.target
```

### 启用服务
```bash
systemctl --user daemon-reload
systemctl --user enable sunshine
systemctl --user start sunshine
```

### 查看状态
```bash
systemctl --user status sunshine
```

### 查看日志
```bash
journalctl --user -u sunshine -f
```

---

## 客户端配置 (Moonlight)

### 安装 Moonlight

**Windows**: https://github.com/moonlight-stream/moonlight-qt/releases

**Android**: Google Play Store

**iOS**: App Store

**Linux**:
```bash
# Arch Linux
sudo pacman -S moonlight-qt

# Ubuntu/Debian
sudo apt install moonlight-qt
```

### 配对步骤

1. 启动 Moonlight 客户端
2. 点击 "Add PC manually"
3. 输入服务器 IP: `192.168.0.74`
4. 输入配对码（显示在 Sunshine Web 界面）
5. 完成配对

### 推荐客户端设置

- **分辨率**: 1920x1080
- **帧率**: 60 FPS
- **比特率**: 20-30 Mbps
- **编码**: H.265 (HEVC)
- **音频**: 立体声
- **V-Sync**: 开启

---

## 性能优化

### 1. CPU 调度优化
```bash
# 设置 Sunshine 进程优先级
sudo renice -n -10 -p $(pgrep sunshine)
```

### 2. GPU 性能模式
```bash
# 设置 NVIDIA GPU 为最大性能模式
nvidia-smi -pm 1
nvidia-smi -pl 300  # 设置功率限制 (根据显卡调整)
```

### 3. 网络优化
```bash
# 增加网络缓冲区
sudo sysctl -w net.core.rmem_max=26214400
sudo sysctl -w net.core.wmem_max=26214400
```

### 4. 禁用不必要的服务
```bash
# 禁用桌面特效
# KDE: 系统设置 -> 显示和监控 -> 混成器 -> 禁用
# GNOME: gnome-tweaks -> 扩展 -> 禁用动画
```

---

## 故障排查

### 问题 1: 无法连接到服务器

**检查**:
```bash
# 检查 Sunshine 是否运行
ps aux | grep sunshine

# 检查端口是否监听
sudo netstat -tlnp | grep 47989

# 检查防火墙
sudo firewall-cmd --list-all
```

### 问题 2: 黑屏或无视频

**检查**:
```bash
# 检查虚拟显示器
DISPLAY=:0 xrandr | grep connected

# 检查 NVENC 是否可用
nvidia-smi -q | grep "Encoder"

# 查看 Sunshine 日志
tail -f ~/.config/sunshine/sunshine.log
```

### 问题 3: 音频无输出

**检查**:
```bash
# 列出音频设备
pactl list sinks short

# 测试音频
speaker-test -t wav -c 2

# 检查 Sunshine 音频配置
grep audio_sink ~/.config/sunshine/sunshine.conf
```

### 问题 4: 延迟过高

**优化**:
- 降低分辨率和比特率
- 使用有线网络连接
- 使用 `nv_preset = p1` (低延迟预设)
- 关闭 V-Sync
- 减少客户端和服务器之间的网络跳数

---

## 监控和调试

### 实时监控
```bash
# GPU 使用率
watch -n 1 nvidia-smi

# 网络流量
iftop -i eth0

# Sunshine 日志
tail -f ~/.config/sunshine/sunshine.log
```

### 性能统计
```bash
# NVENC 使用率
nvidia-smi dmon -s u

# 帧率统计
DISPLAY=:0 glxgears -info
```

---

## 安全建议

1. **更改默认密码**: 首次登录 Web 界面后立即更改
2. **使用 HTTPS**: Sunshine 默认使用自签名证书
3. **限制访问**: 配置防火墙仅允许信任的 IP
4. **定期更新**: 保持 Sunshine 和 NVIDIA 驱动最新

---

## 参考资源

- **Sunshine GitHub**: https://github.com/LizardByte/Sunshine
- **Moonlight 官网**: https://moonlight-stream.org/
- **NVENC 文档**: https://developer.nvidia.com/nvidia-video-codec-sdk

---

**版本**: 1.0
**更新**: 2026-02-04
