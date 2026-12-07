[简体中文](README.md) · [English](README.en.md)

# calico — fastfetch 主题（圆头像 + 分块方框）

一个偏「仪表盘」风格的 fastfetch 配置：左边是圆形头像（kitty 图形协议），右边信息按 `Hardware /
Software / Desktop / Uptime / 色卡` 分成四组，每组用灰色方框框起来，靠 Nerd Font 图标做层级。

```
┌───────────────────────── Hardware ─────────────────────────┐
│  PC     ThinkPad X1 Carbon Gen 10
│ ├CPU    Intel Core i7-1260P (12) @ 4.70 GHz
│ ├GPU    Intel Iris Xe Graphics
│ ├RAM    50% [━━━━━━━━━━━━────────────] 15.32 GiB
│ ├Swap    3% [━───────────────────────] 8.00 GiB
│ └Disk   45% [━━━━━━━━━━───────────────] 476.94 GiB
└────────────────────────────────────────────────────────────┘
┌───────────────────────── Software ─────────────────────────┐
│  OS     Arch Linux x86_64
│ ├Kernel 6.12.1-arch1-1
│ ├BIOS   ...
│ ├Pkgs   1234 (pacman), 12 (flatpak)
│ └Shell  fish 3.x
└────────────────────────────────────────────────────────────┘
┌───────────────────────── Desktop ──────────────────────────┐
│  DE     ...
│ ├LM     ...
│ ├WM     Hyprland (Wayland)
│ ├Theme  ...
│ └Term   kitty 0.4x
└────────────────────────────────────────────────────────────┘
┌─────────────── Uptime / Age / DateTime ────────────────────┐
│  OS Age 123 days
│  Uptime 2 days, 3 hours
│  DateTime 2026-12-03 10:20:33
└────────────────────────────────────────────────────────────┘
  ● ● ● ● ● ● ● ●
```

## 包里有什么

| 文件 | 作用 |
| --- | --- |
| `config.jsonc` | 主配置，logo 用 `~/.config/fastfetch/avatar.png`（圆形头像） |
| `config-arch.jsonc` | 同款布局，logo 换成内置 Arch 图标，没有头像图片时也能用 |
| `avatar-circle.py` | 把 `~/.face`（或指定图片）裁成圆形、四角透明，输出 `avatar.png` |
| `distro-icon.sh` | 读 `/etc/os-release` 输出对应发行版的 Nerd Font 图标（`nf-linux-*`），匹配不到退回通用 `nf-dev-linux` |
| `install.sh` | 一键安装到 `~/.config/fastfetch/`，自动备份你原来的配置 |

包里**不含**头像原图，自己用自己的照片生成。

## 依赖

- `fastfetch` ≥ 2.72（配置用了 `logo.padding`、`symbol: circle` 等字段）
- 一款 Nerd Font（如 `ttf-jetbrains-mono-nerd`、`ttf-nerd-fonts-symbols`），否则那些图标会显示成方块
- 支持 **kitty 图形协议** 的终端才能显示头像：kitty / ghostty / wezterm / Konsole(6+) 等。
  foot、alacritty、xterm 这类不支持，直接用 Arch logo 版即可
- 生成头像需要 `python-pillow`

```bash
# Arch / CachyOS
sudo pacman -S fastfetch ttf-jetbrains-mono-nerd python-pillow
```

## 从 pacman 源安装（Arch / CachyOS）

包发布在自建源 [aur.mismiaow.icu](https://aur.mismiaow.icu/)（个人仓库，不是官方 AUR），源码和签名二进制两条路都有。

二进制（推荐，不用装构建工具）：

```bash
curl -O https://aur.mismiaow.icu/mismiaow.gpg
sudo pacman-key --add mismiaow.gpg
sudo pacman-key --lsign-key F22055A5A2C852DF

# /etc/pacman.conf 追加：
# [mismiaow]
# SigLevel = Required DatabaseOptional
# Server = https://aur.mismiaow.icu/x86_64

sudo pacman -Sy
sudo pacman -S calico
calico-install          # 装到 ~/.config/fastfetch；--arch 用 Arch logo
```

源码（AUR 风格，clone 下来自己编）：

```bash
git clone https://aur.mismiaow.icu/calico.git
cd calico
makepkg -si
```

## 从 tarball 安装

```bash
tar -xzf calico-1.0.1.tar.gz && cd calico-1.0.1
./install.sh          # 头像版：自动用 ~/.face 生成圆形头像
./install.sh --arch   # Arch logo 版：不需要任何图片
```

安装脚本会：

1. 复制配置到 `${XDG_CONFIG_HOME:-~/.config}/fastfetch/`
2. 原来就有 `config.jsonc` 的话先备份成 `config.jsonc.bak.<时间戳>`
3. 头像版会调 `avatar-circle.py` 生成 `avatar.png`；`~/.face` 不存在或缺 Pillow 时自动退回 Arch logo 版
4. 用 `distro-icon.sh` 按发行版自动替换 OS 行的图标（CachyOS → `nf-linux-cachyos`，认不出就用 `nf-dev-linux`）

## 手动安装

```bash
mkdir -p ~/.config/fastfetch
cp config.jsonc config-arch.jsonc avatar-circle.py ~/.config/fastfetch/
chmod +x ~/.config/fastfetch/avatar-circle.py

~/.config/fastfetch/avatar-circle.py            # 用 ~/.face 生成头像
~/.config/fastfetch/avatar-circle.py 我的图.png  # 或指定图片

fastfetch
```

没头像图片就换成 Arch 版：

```bash
cp ~/.config/fastfetch/config-arch.jsonc ~/.config/fastfetch/config.jsonc
```

## 常用自定义

- **头像大小**：`logo.width`（默认 28 列），`logo.padding.top/left/right` 微调位置
- **分组颜色**：每组 `keyColor` 依次是 `green`（硬件）/ `yellow`（软件）/ `blue`（桌面）/ `magenta`（时间）
- **对齐**：所有条目的 `keyWidth` 是 15，键名里补了空格让 `│ ├` 前缀对齐；改键名时保持宽度一致就不歪
- **方框宽度**：`custom` 模块里 `┌─── Hardware ───┐` 这类字符串要手改，一行 62 个字符左右；改完记得上下框一起改
- **内存 / Swap / 磁盘的进度条**：显示格式是 `百分比 [柱状条] 总容量`，格式串分别在对应模块的 `format` 里（`{percentage} {percentage-bar} {total}`，磁盘用 `{size-percentage} {size-percentage-bar} {size-total}`）。柱状条来自全局 `display.bar`：`width` 是条长（24），`char.elapsed/total` 是 `━` / `─`（填充段实线、剩余段细线），`color.total` 用 `light_black` 让剩余段变暗。`display.percent.width: 3` 把百分比右对齐（` 89%` / `  7%` / `100%` 同宽），这样百分比、进度条、总容量三列在 RAM / Swap / Disk 之间严格对齐。每个模块的 `percent.type` 里带 `bar` 才出条，带 `num-color` 百分比按占用率变色，带 `bar-monochrome` 时整条按当前状态取色（绿 → 黄 → 红），去掉它则是段内渐变
- **磁盘只显示根分区**：`disk` 模块里 `folders` 固定为 `/`。想同时看别的分区就复制一份模块，改 `folders` 和 `key`（中间的行用 `│ ├`、最后一行才用 `│ └`），不要把多个分区都塞进同一个 `└` 模块，否则树的结尾会被画断
- **OS 图标**：`os` 模块的 `key` 是 `{icon} OS`，图标放在 `keyIcon` 里。`install.sh` 会用 `distro-icon.sh` 按发行版自动换成 `nf-linux-*`；想手动改就编辑 `keyIcon`（CachyOS `\uf385`、通用 Linux `\ue712`），新发行版加到 `distro-icon.sh` 的 `lookup()` 里即可
- **模块增减**：直接删/加 `modules` 数组里的条目，顺序即从上往下的顺序
- **色卡**：最后那个 `colors` 模块把 `symbol` 设成 `circle`，`paddingLeft: 3` 是为了和上面的缩进对齐

## 每次开终端自动显示

```bash
# bash
echo 'fastfetch' >> ~/.bashrc

# zsh
echo 'fastfetch' >> ~/.zshrc

# fish（~/.config/fish/config.fish）
function fish_greeting
    fastfetch
end
```

## 排错

| 现象 | 原因 |
| --- | --- |
| 图标变方块 / 问号 | 终端字体没设成 Nerd Font 系 |
| 左边没有头像，只有文字 | 终端不支持 kitty 图形协议 → 用 `config-arch.jsonc` |
| 头像缩小成一坨 / 位置偏 | 调 `logo.width` 和 `logo.padding`；`kitty-direct` 按像素缩放，宽度值越大头像越大 |
| 头像没生成 | 缺 `python-pillow`，或 `~/.face` 不存在 |
| 方框对不齐 | 键名宽度没保持 15，或终端字体是比例字体（请用等宽 Nerd Font） |

配置在 fastfetch 2.72.0（Arch / CachyOS，kitty + fish）上验证通过。
