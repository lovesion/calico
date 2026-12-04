#!/usr/bin/env bash
# fastfetch 方案安装脚本
#   默认：头像 logo 版（会用 ~/.face 生成圆形头像）
#   -a / --arch：Arch logo 版（不需要头像图片）
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch"
MODE="avatar"

case "${1:-}" in
  -a|--arch) MODE="arch" ;;
  -h|--help)
    sed -n '2,4p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
    exit 0
    ;;
esac

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[✓]\033[0m %s\n' "$*"; }

use_arch_logo() {
  cp "$SRC/config-arch.jsonc" "$DEST/config.jsonc"
  MODE="arch"
}

info "目标目录：$DEST"
mkdir -p "$DEST"

# 备份已有配置，避免覆盖别人的方案
if [[ -f "$DEST/config.jsonc" ]] && ! cmp -s "$DEST/config.jsonc" "$SRC/config.jsonc"; then
  bak="$DEST/config.jsonc.bak.$(date +%Y%m%d-%H%M%S)"
  cp "$DEST/config.jsonc" "$bak"
  warn "检测到已有配置，已备份到 $bak"
fi

cp "$SRC/config.jsonc" "$SRC/config-arch.jsonc" "$DEST/"
install -m 755 "$SRC/avatar-circle.py" "$DEST/avatar-circle.py"

if [[ "$MODE" == "arch" ]]; then
  use_arch_logo
  ok "已使用 Arch logo 版配置"
else
  if [[ -f "$DEST/avatar.png" ]]; then
    ok "已有头像 $DEST/avatar.png，保持不动"
  elif [[ ! -f "$HOME/.face" ]]; then
    warn "没找到 ~/.face（系统头像），先改用 Arch logo 版"
    warn "想换回头像：把照片存成 ~/.face，再执行 $DEST/avatar-circle.py，然后 cp $DEST/config.jsonc.orig $DEST/config.jsonc"
    cp "$SRC/config.jsonc" "$DEST/config.jsonc.orig"
    use_arch_logo
  elif ! python3 -c 'import PIL' 2>/dev/null; then
    warn "缺少 python-pillow，无法生成圆形头像，先改用 Arch logo 版"
    warn "装好后执行：sudo pacman -S python-pillow && $DEST/avatar-circle.py，然后 cp $DEST/config.jsonc.orig $DEST/config.jsonc"
    cp "$SRC/config.jsonc" "$DEST/config.jsonc.orig"
    use_arch_logo
  else
    python3 "$DEST/avatar-circle.py"
    ok "已用 ~/.face 生成圆形头像"
  fi
fi

if [[ -x "$SRC/distro-icon.sh" ]]; then
  os_icon="$("$SRC/distro-icon.sh")"
  for f in "$DEST/config.jsonc" "$DEST/config-arch.jsonc"; do
    [[ -f "$f" ]] && sed -i "s|\"keyIcon\": \"[^\"]*\"|\"keyIcon\": \"$os_icon\"|" "$f"
  done
  os_id="$(sed -n 's/^ID=//p' /etc/os-release 2>/dev/null | tr -d '"' | head -n1)"
  ok "OS 行图标已按发行版匹配（${os_id:-unknown}）"
else
  warn "找不到 distro-icon.sh，OS 行保持通用 Linux 图标"
fi

echo
echo "现在运行 fastfetch 看效果。"
echo "  切换 logo：cp $DEST/config-arch.jsonc $DEST/config.jsonc   （Arch logo）"
echo "             cp $DEST/config.jsonc.orig  $DEST/config.jsonc   （头像版，需先有 avatar.png）"
echo "  换头像：    $DEST/avatar-circle.py 你的图片.png"
echo "  每次开终端自动显示：把 fastfetch 加进 ~/.bashrc / ~/.zshrc / fish_greeting"
