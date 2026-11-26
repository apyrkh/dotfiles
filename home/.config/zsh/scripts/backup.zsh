# backup-hdd - copy laptop data to the external HDD ("Sage HDD")
# Usage:
#   backup-hdd [-n]
# Options:
#   -n dry run: list what would be copied, replaced or deleted
# Notes:
#   Target is "/Volumes/Sage HDD/@Mac-backup"; it must contain a .backup-target marker.
#   It is an exact copy: files deleted or replaced on the laptop move to
#   @Mac-backup/_deleted/<date>/ and are pruned after 90 days.
#   Git repos are skipped, their remote is the backup. Layout: ~/.dotfiles/docs/storage.md
backup-hdd() {
  local dest="/Volumes/Sage HDD/@Mac-backup"
  local keep_days=90

  # "source:target", target is relative to $dest
  local sources=(
    "$HOME/@Archive:@Archive"
    "$HOME/@Media:@Media"
    "$HOME/@Memories:@Memories"
    "$HOME/@Personal:@Personal"
    "$HOME/@Projects:@Projects"
    "$HOME/@Vault:@Vault"
    "$HOME/@Work:@Work"
    "$HOME/My Drive:@Cloud/GoogleDrive"
    "$HOME/Library/Mobile Documents/com~apple~CloudDocs:@Cloud/iCloud"
  )

  # A leading "/" anchors the pattern to the root of each source
  local excludes=(
    # git repos (@Projects, @Work)
    "/github.com/" "/bitbucket.org/" "/renovation-os/"
    # rebuildable or junk
    "node_modules/" ".next/" "dist/" ".cache/" ".DS_Store" "._*" $'Icon\r'
  )

  local -a dry=()
  case "$1" in
    "") ;;
    -n) dry=(--dry-run --itemize-changes) ;;
    *) print -u2 "Usage: backup-hdd [-n]"; return 1 ;;
  esac

  if [[ ! -f "$dest/.backup-target" ]]; then
    print -u2 "backup-hdd: $dest/.backup-target not found (HDD not connected?)"
    return 1
  fi
  if ! rsync --version 2>/dev/null | head -1 | grep -q 'version 3\.'; then
    print -u2 "backup-hdd: rsync 3.x required (macOS: brew install rsync)"
    return 1
  fi

  # exFAT has no owners, permissions or symlinks, so -rt instead of -a.
  # --modify-window: exFAT time precision.
  local -a opts=(-rt --modify-window=1 --delete --mkpath --info=progress2,stats1)
  local pattern
  for pattern in $excludes; do
    opts+=(--exclude="$pattern")
  done

  local today="$(date +%F)" pair src target rc=0
  for pair in $sources; do
    src="${pair%:*}" target="${pair##*:}"
    if [[ ! -d "$src" ]]; then
      print -u2 "backup-hdd: skip $src (not found)"
      continue
    fi
    print "\n==> $src -> $target"
    rsync $opts $dry --backup --backup-dir="$dest/_deleted/$today/$target" \
      "$src/" "$dest/$target/" || rc=1
  done

  if (( ! ${#dry} )); then
    # macOS tags every written file with com.apple.provenance; exFAT stores it
    # as a ._ file next to each copy, so drop them (excluded above, never synced)
    find "$dest" -type f -name '._*' -delete
    if [[ -d "$dest/_deleted" ]]; then
      find "$dest/_deleted" -mindepth 1 -maxdepth 1 -type d -mtime +$keep_days -exec rm -rf {} +
    fi
  fi

  print "\n==> Free space on HDD"
  df -h "$dest" | tail -1
  return $rc
}
