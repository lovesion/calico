[English](README.en.md) · [简体中文](README.md)

# calico — a fastfetch theme (round avatar + boxed sections)

A dashboard-ish fastfetch config: a round avatar on the left (kitty graphics
protocol) and information split into four groups on the right — `Hardware /
Software / Desktop / Uptime / colors` — each enclosed in a grey box, with Nerd
Font icons providing hierarchy.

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

## What's in the package

| File | Purpose |
| --- | --- |
| `config.jsonc` | Main config; logo is `~/.config/fastfetch/avatar.png` (round avatar) |
| `config-arch.jsonc` | Same layout with the built-in Arch logo, for when you have no avatar |
| `avatar-circle.py` | Crops `~/.face` (or a given image) into a circle with transparent corners, writes `avatar.png` |
| `distro-icon.sh` | Reads `/etc/os-release` and prints the matching Nerd Font distro icon (`nf-linux-*`), falling back to `nf-dev-linux` |
| `install.sh` | Installs into `~/.config/fastfetch/` and backs up the previous config |

The package **does not** include an avatar image; generate one from your own
photo.

## Dependencies

- `fastfetch` ≥ 2.72 (the config uses `logo.padding`, `symbol: circle`, etc.)
- A Nerd Font (e.g. `ttf-jetbrains-mono-nerd`, `ttf-nerd-fonts-symbols`),
  otherwise the icons render as boxes
- A terminal that supports the **kitty graphics protocol** for the avatar:
  kitty / ghostty / wezterm / Konsole (6+), etc. foot, alacritty, and xterm do
  not; use the Arch-logo variant there
- `python-pillow` to generate the avatar

```bash
# Arch / CachyOS
sudo pacman -S fastfetch ttf-jetbrains-mono-nerd python-pillow
```

## Install from the pacman repo (Arch / CachyOS)

The package lives in a self-hosted repo,
[aur.mismiaow.icu](https://aur.mismiaow.icu/) (personal repo, not the official
AUR), with both source and signed-binary paths.

Binary (recommended; no build tools needed):

```bash
curl -O https://aur.mismiaow.icu/mismiaow.gpg
sudo pacman-key --add mismiaow.gpg
sudo pacman-key --lsign-key F22055A5A2C852DF

# Append to /etc/pacman.conf:
# [mismiaow]
# SigLevel = Required DatabaseOptional
# Server = https://aur.mismiaow.icu/x86_64

sudo pacman -Sy
sudo pacman -S calico
calico-install          # installs to ~/.config/fastfetch; --arch uses the Arch logo
```

Source (AUR style; clone and build):

```bash
git clone https://aur.mismiaow.icu/calico.git
cd calico
makepkg -si
```

## Install from the tarball

```bash
tar -xzf calico-1.0.1.tar.gz && cd calico-1.0.1
./install.sh          # avatar variant: generates a round avatar from ~/.face
./install.sh --arch   # Arch-logo variant: needs no image
```

The installer will:

1. Copy the config to `${XDG_CONFIG_HOME:-~/.config}/fastfetch/`
2. Back up an existing `config.jsonc` to `config.jsonc.bak.<timestamp>`
3. For the avatar variant, run `avatar-circle.py` to produce `avatar.png`; if
   `~/.face` is missing or Pillow is absent, fall back to the Arch-logo variant
4. Replace the OS icon with `distro-icon.sh` by distro (CachyOS →
   `nf-linux-cachyos`, unknown → `nf-dev-linux`)

## Manual install

```bash
mkdir -p ~/.config/fastfetch
cp config.jsonc config-arch.jsonc avatar-circle.py ~/.config/fastfetch/
chmod +x ~/.config/fastfetch/avatar-circle.py

~/.config/fastfetch/avatar-circle.py            # generate from ~/.face
~/.config/fastfetch/avatar-circle.py my-photo.png  # or a given image

fastfetch
```

No image? Switch to the Arch variant:

```bash
cp ~/.config/fastfetch/config-arch.jsonc ~/.config/fastfetch/config.jsonc
```

## Common customizations

- **Avatar size**: `logo.width` (28 columns by default); fine-tune position with
  `logo.padding.top/left/right`
- **Group colors**: each group's `keyColor` is `green` (hardware) / `yellow`
  (software) / `blue` (desktop) / `magenta` (time)
- **Alignment**: every entry uses `keyWidth: 15`; the key names are padded so
  the `│ ├` prefixes line up. Keep the width identical when renaming keys
- **Box width**: strings such as `┌─── Hardware ───┐` in the `custom` module are
  hand-written, about 62 characters per line. Change top and bottom together
- **RAM / Swap / Disk bars**: the format is `percentage [bar] total`, set per
  module with `{percentage} {percentage-bar} {total}` (disk:
  `{size-percentage} {size-percentage-bar} {size-total}`). The bar comes from
  the global `display.bar`: `width` is the bar length (24), `char.elapsed/total`
  are `━` / `─` (solid fill, thin remainder), and `color.total` is
  `light_black` to dim the remainder. `display.percent.width: 3` right-aligns
  percentages (` 89%` / `  7%` / `100%`), so percentage, bar, and total line up
  across RAM / Swap / Disk. A module needs `bar` in `percent.type` to draw the
  bar; `num-color` colors the percentage by usage; `bar-monochrome` colors the
  whole bar by current state (green → yellow → red), and removing it gives a
  within-bar gradient
- **Disk shows only the root partition**: `disk` uses `folders = ["/"]`. To show
  another partition, duplicate the module and change `folders` and `key` (use
  `│ ├` for middle rows and `│ └` only for the last row). Do not put several
  partitions in one `└` module or the tree ending breaks
- **OS icon**: the `os` module uses `key: "{icon} OS"` with the icon in
  `keyIcon`. `install.sh` replaces it with `nf-linux-*` via `distro-icon.sh`;
  to change it by hand edit `keyIcon` (CachyOS `\uf385`, generic Linux
  `\ue712`), and add new distros to `lookup()` in `distro-icon.sh`
- **Modules**: add or remove entries in the `modules` array; order is top to
  bottom
- **Color swatch**: the final `colors` module uses `symbol: circle`;
  `paddingLeft: 3` aligns it with the indentation above

## Show it on every terminal launch

```bash
# bash
echo 'fastfetch' >> ~/.bashrc

# zsh
echo 'fastfetch' >> ~/.zshrc

# fish (~/.config/fish/config.fish)
function fish_greeting
    fastfetch
end
```

## Troubleshooting

| Symptom | Cause |
| --- | --- |
| Icons are boxes / question marks | Terminal font is not a Nerd Font |
| No avatar, text only | Terminal lacks kitty graphics protocol → use `config-arch.jsonc` |
| Avatar is tiny or offset | Tune `logo.width` and `logo.padding`; `kitty-direct` scales in pixels, so a larger width gives a larger avatar |
| Avatar was not generated | `python-pillow` missing, or `~/.face` does not exist |
| Boxes are misaligned | Key width is not 15, or the terminal font is proportional (use a monospace Nerd Font) |

Verified with fastfetch 2.72.0 (Arch / CachyOS, kitty + fish).
