# 🧹 mac-cleaner

lang: **en** | [ru](README.ru.md)

Minimal macOS clutter cleanup tool — only for School 21 Macs

## ✨ Features

- Clears user caches and trash
- Works via one simple command
- Shows how much space was freed
- Tracks lifetime cleanup statistics

## ⚡ 3-second installation

Just run this command in your terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/mpushkarev/mac-cleaner/main/scripts/install.sh | bash
```

After installation, **restart your terminal** and use the `free-my-mac` command from any directory.

## 🛠️ Usage

Run `free-my-mac` in any directory.
By default (without flags), it performs a **soft clean**.

```bash
# Default: Soft clean (safe caches only)
free-my-mac

# Purge clean ONLY (deep clean)
free-my-mac -p

# Full clean (both soft and purge combined)
free-my-mac -sp

# View lifetime cleanup statistics
free-my-mac stats
```

## 🗑️ Uninstall

To remove mac-cleaner, simply run:

```bash
free-my-mac uninstall
```
