#!/usr/bin/env bash
# 根据 /etc/os-release 输出当前发行版对应的 Nerd Font 图标
# 匹配不到时退回通用 Linux 图标 nf-dev-linux (U+E712)
#
# 用法：
#   ./distro-icon.sh            # 输出图标字符
#   ./distro-icon.sh --hex      # 输出十六进制码位（调试用）
#
# 新增发行版：在 lookup() 里加一行，图标名见
#   https://www.nerdfonts.com/cheat-sheet  （搜 nf-linux-*）
set -euo pipefail

ID=""
ID_LIKE=""
if [[ -r /etc/os-release ]]; then
  # shellcheck disable=SC1091
  . /etc/os-release
  ID="${ID:-}"
  ID_LIKE="${ID_LIKE:-}"
fi

lookup() {
  case "$1" in
    # Arch 系
    cachyos)             printf '\U000f385' ;; # nf-linux-cachyos
    arch|archarm)        printf '\U000f303' ;; # nf-linux-archlinux
    endeavouros)         printf '\U000f322' ;;
    manjaro|manjaro-arm) printf '\U000f312' ;;
    garuda)              printf '\U000f337' ;;
    artix)               printf '\U000f31f' ;;
    arcolinux)           printf '\U000f346' ;;
    archcraft)           printf '\U000f345' ;;
    biglinux)            printf '\U000f347' ;;
    xerolinux)           printf '\U000f34a' ;;
    # Debian 系
    ubuntu)              printf '\U000f31b' ;;
    debian)              printf '\U000f306' ;;
    linuxmint)           printf '\U000f30e' ;;
    pop)                 printf '\U000f32a' ;;
    elementary)          printf '\U000f309' ;;
    zorin)               printf '\U000f32f' ;;
    kali)                printf '\U000f327' ;;
    parrot)              printf '\U000f329' ;;
    deepin)              printf '\U000f321' ;;
    mx)                  printf '\U000f33f' ;;
    raspbian)            printf '\U000f315' ;;
    trisquel)            printf '\U000f344' ;;
    tails)               printf '\U000f343' ;;
    # RPM 系
    fedora)              printf '\U000f30a' ;;
    nobara)              printf '\U000f380' ;;
    rhel|ol)             printf '\U000f316' ;;
    centos)              printf '\U000f304' ;;
    rocky)               printf '\U000f32b' ;;
    almalinux)           printf '\U000f31d' ;;
    # SUSE 系
    opensuse-tumbleweed) printf '\U000f37d' ;;
    opensuse-leap)       printf '\U000f37e' ;;
    opensuse|suse|sles)  printf '\U000f314' ;;
    # 其他
    nixos)               printf '\U000f313' ;;
    gentoo)              printf '\U000f30d' ;;
    void)                printf '\U000f32e' ;;
    alpine)              printf '\U000f300' ;;
    slackware)           printf '\U000f318' ;;
    solus)               printf '\U000f32d' ;;
    mageia)              printf '\U000f310' ;;
    mandriva|openmandriva) printf '\U000f311' ;;
    openwrt)             printf '\U000f382' ;;
    freebsd)             printf '\U000f30c' ;;
    illumos)             printf '\U000f326' ;;
    guix)                printf '\U000f325' ;;
    parabola)            printf '\U000f340' ;;
    qubes)               printf '\U000f342' ;;
    postmarketos)        printf '\U000f374' ;;
    crystal)             printf '\U000f348' ;;
    locos)               printf '\U000f349' ;;
    kde-neon)            printf '\U000f331' ;;
    kubuntu)             printf '\U000f333' ;;
    *) return 1 ;;
  esac
}

for candidate in $ID $ID_LIKE; do
  if out="$(lookup "$candidate")"; then
    if [[ "${1:-}" == "--hex" ]]; then
      printf 'U+%04X\n' "'${out}" 2>/dev/null || printf '%s\n' "$out" | od -An -tx1
    else
      printf '%s' "$out"
    fi
    exit 0
  fi
done

if [[ "${1:-}" == "--hex" ]]; then
  printf 'U+E712\n'
else
  printf '\U0000e712' # nf-dev-linux
fi
