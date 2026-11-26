# backup-hdd - copy laptop data to the external HDD ("Sage HDD")
# Usage:
#   backup-hdd [-n]
# Options:
#   -n dry run: show what changed since the last backup, copy nothing
# Notes:
#   Each run makes a fresh full copy and keeps the one before it:
#     @Mac-backup           latest state of the laptop
#     @Mac-backup-prev      state from the run before
#   The old previous copy is removed only after the new copy succeeds.
#   The HDD must have a .backup-target marker in its root.
#   Git repos are skipped, their remote is the backup. Layout: ~/.dotfiles/docs/storage.md
backup-hdd() {
  local hdd="/Volumes/Sage HDD"
  local current="$hdd/@Mac-backup"
  local previous="$hdd/@Mac-backup-prev"
  local incoming="$hdd/@Mac-backup-incomplete"

  # "source:target", target is relative to the backup folder
  local sources=(
    "$HOME/@Archive:@Archive"
    "$HOME/@Media:@Media"
    "$HOME/@Memories:@Memories"
    "$HOME/@Personal:@Personal"
    "$HOME/@Projects:@Projects"
    "$HOME/@Vault:@Vault"
    "$HOME/@Work:@Work"
    # cloud drives: only the important folders, the rest lives in the cloud
    "$HOME/My Drive/@Access:@Cloud/GoogleDrive/@Access"
    "$HOME/My Drive/@Finance:@Cloud/GoogleDrive/@Finance"
    "$HOME/My Drive/@Library:@Cloud/GoogleDrive/@Library"
  )

  # A leading "/" anchors the pattern to the root of each source
  local excludes=(
    # git repos (@Projects, @Work)
    "/github.com/" "/bitbucket.org/" "/renovation-os/"
    # rebuildable or junk
    "node_modules/" ".next/" "dist/" ".cache/" ".DS_Store" "._*" $'Icon\r'
  )

  local dry=0
  case "$1" in
    "") ;;
    -n) dry=1 ;;
    *) print -u2 "Usage: backup-hdd [-n]"; return 1 ;;
  esac

  if [[ ! -f "$hdd/.backup-target" ]]; then
    print -u2 "backup-hdd: $hdd/.backup-target not found (HDD not connected?)"
    return 1
  fi
  if ! rsync --version 2>/dev/null | head -1 | grep -q 'version 3\.'; then
    print -u2 "backup-hdd: rsync 3.x required (macOS: brew install rsync)"
    return 1
  fi

  # exFAT has no owners, permissions or symlinks, so -rt instead of -a.
  # --modify-window: exFAT time precision.
  # --iconv: macOS exFAT lists names decomposed (NFD) while APFS keeps them
  # composed (NFC); without it every "ż", "ё"... file looks changed.
  local -a opts=(-rt --modify-window=1 --mkpath --iconv=utf-8,utf-8-mac)
  local pattern
  for pattern in $excludes; do
    opts+=(--exclude="$pattern")
  done

  local pair src target rc=0

  if (( dry )); then
    print "Changes since the last backup ($current):"
    for pair in $sources; do
      src="${pair%:*}" target="${pair##*:}"
      [[ -d "$src" ]] || continue
      rsync $opts --delete --dry-run --itemize-changes "$src/" "$current/$target/" |
        grep -v '^\.d' | sed "s|^|  $target: |"
    done
    return 0
  fi

  # Leftover from an interrupted run
  rm -rf "$incoming" || { print -u2 "backup-hdd: cannot remove $incoming"; return 1; }

  for pair in $sources; do
    src="${pair%:*}" target="${pair##*:}"
    if [[ ! -d "$src" ]]; then
      print -u2 "backup-hdd: skip $src (not found)"
      continue
    fi
    print "\n==> $src -> $target"
    rsync $opts --info=progress2,stats1 "$src/" "$incoming/$target/" || rc=1
  done

  if (( rc )); then
    print -u2 "\nbackup-hdd: copy failed; $current and $previous are untouched"
    return 1
  fi

  # macOS tags every written file with com.apple.provenance; exFAT stores it
  # as a ._ file next to each copy. Errors are sidecars already removed with their file.
  /usr/bin/find "$incoming" -type f -name '._*' -delete 2>/dev/null

  # Rotate: incomplete -> current -> previous, drop the old previous
  rm -rf "$previous" || { print -u2 "backup-hdd: cannot remove $previous"; return 1; }
  [[ -d "$current" ]] && mv "$current" "$previous"
  mv "$incoming" "$current"

  print "\n==> Done: $current (previous state: $previous)"
  df -h "$hdd" | tail -1
}
