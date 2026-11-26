# rsync — fast incremental copy

Copies only new and changed files. macOS ships `openrsync` (2.6.9-compatible); `install-mac.sh`
installs rsync 3 from Homebrew, which `.zshenv` puts first on PATH.

## Check version

```bash
rsync --version | head -1    # must say "version 3.x"
```

## Common tasks

```bash
# Mirror a folder (trailing "/" on src = copy its contents, not the folder itself)
rsync -a --delete --info=progress2 src/ dest/

# Dry run: show what would change, copy nothing
rsync -a --delete --dry-run --itemize-changes src/ dest/

# Keep deleted/replaced files instead of losing them
rsync -a --delete --backup --backup-dir=/path/_deleted/$(date +%F) src/ dest/

# Skip folders
rsync -a --exclude=node_modules/ --exclude=.git/ src/ dest/

# To exFAT/FAT disks: no owners, permissions or symlinks there
rsync -rt --modify-window=1 src/ /Volumes/Disk/dest/
```

## Laptop backup to the external HDD

`backup-hdd` (from `home/.config/zsh/scripts/backup.zsh`) wraps rsync. Layout and rules:
[storage.md](../storage.md).

```bash
backup-hdd -n    # what changed since the last backup (copies nothing)
backup-hdd       # fresh full copy -> @Mac-backup, old one -> @Mac-backup-prev
```

For more: `man rsync`
