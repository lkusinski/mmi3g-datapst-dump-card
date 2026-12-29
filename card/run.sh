#!/bin/ksh
# A8 D4 GEM/DataPST dump card (2026-12-29) - read-only, offline.
SDPATH="${1:-/mnt/sdcard10t12}"
export SDPATH
[ -f "$SDPATH/scripts/common/platform.sh" ] && . "$SDPATH/scripts/common/platform.sh"
mkdir "$SDPATH/var" 2>/dev/null || true
SHOW="/tmp/showScreenGEM"
SHOW_PID=""
if [ -x "$SDPATH/bin/showScreen" ] && [ -f "$SDPATH/lib/wait.png" ]; then
    cp "$SDPATH/bin/showScreen" "$SHOW" 2>/dev/null
    chmod +x "$SHOW" 2>/dev/null
    [ -x "$SHOW" ] && { "$SHOW" "$SDPATH/lib/wait.png" & SHOW_PID=$!; }
fi
{
  echo "DataPST dump card start $(date)"
  ksh "$SDPATH/scripts/gem_dump.sh" "$SDPATH"
  echo "DataPST dump card finished $(date)"
} > "$SDPATH/var/card.log" 2>&1
if [ -d "$SDPATH" ] && [ -e "$SDPATH/copie_scr.sh" ] && [ -x "$SHOW" ]; then
    [ -n "$SHOW_PID" ] && { kill "$SHOW_PID" 2>/dev/null; sleep 1; }
    SCREEN=done
    ls "$SDPATH"/var/gem-*.txt >/dev/null 2>&1 || SCREEN=fail
    [ -f "$SDPATH/lib/${SCREEN}.png" ] || SCREEN=done
    sync
    "$SHOW" "$SDPATH/lib/${SCREEN}.png"
fi
