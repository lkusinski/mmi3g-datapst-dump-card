#!/bin/ksh
# A8 D4 MMI 3G+ - read-only GEM/DataPST dump + AA runtime snapshot.
# Writes only to the SD card. No flash/DataPST/GEM writes, no network.
SDPATH="${1:-/mnt/sdcard10t12}"
export SDPATH
[ -f "$SDPATH/scripts/common/platform.sh" ] && . "$SDPATH/scripts/common/platform.sh"
mkdir "$SDPATH/var" 2>/dev/null || true
STAMP="$(getTime 2>/dev/null)"
[ -n "$STAMP" ] || STAMP="$(date +%Y%m%d_%H%M%S 2>/dev/null)"
[ -n "$STAMP" ] || STAMP="now"
REPORT="$SDPATH/var/gem-${STAMP}.txt"
DUMPDIR="$SDPATH/var/gem-dump-${STAMP}"
mkdir -p "$DUMPDIR" 2>/dev/null || true
SQLITE="$SDPATH/bin/sqlite3"
[ -x "$SQLITE" ] || SQLITE="sqlite3"
sec() { echo; echo "===== $* ====="; }
run() { echo; echo "\$ $*"; "$@" 2>&1; }

{
echo "MMI 3G+ read-only DataPST/GEM-settings + runtime dump"
echo "unit date: $(date 2>/dev/null)"
echo "stamp: ${STAMP}"

sec SYSTEM
run uname -a
run cat /dev/shmem/sw_trainname.txt
run cat /etc/version/MainUnit-version.txt
run cat /etc/hwSample
run mount

sec "DATAPST COPIES (all tables, raw)"
for DB in /HBpersistence/DataPST.db /mnt/efs-persist/DataPST.db /mnt/hmisql/DataPST.db; do
    [ -f "$DB" ] || { echo "missing $DB"; continue; }
    echo
    echo "--- DB $DB"
    ls -l "$DB" 2>&1
    cksum "$DB" 2>&1
    name=$(echo "$DB" | sed 's#/#_#g')
    cp "$DB" "$DUMPDIR/DataPST${name}.db" 2>&1
    ls -l "$DUMPDIR/DataPST${name}.db" 2>&1
    run "$SQLITE" "$DB" ".tables"
    run "$SQLITE" "$DB" ".schema"
    for T in tb_intvalues tb_stringvalues tb_buffervalues tb_arrayvalues; do
        echo "--- rows $T"
        "$SQLITE" "$DB" "SELECT * FROM $T;" 2>&1
    done
done

sec "GEM / MENU / APP CONNECT FILES"
run ls -l /mnt/efs-system/lsd/DSITracer.jar /mnt/efs-system/lsd/lsd.jxe /mnt/efs-system/lsd/lsd.sh /mnt/efs-system/lsd/lsd.sh.mmi3gplus-factory
run ls -la /mnt/efs-persist/mmi3gplus /mnt/efs-system/mmi3gplus
for f in aa.conf aa-diary.log aa-last.log start.log boot.ok marker enabled disabled fails short late; do
    [ -f "/mnt/efs-persist/mmi3gplus/$f" ] && { echo "--- state/$f"; cat "/mnt/efs-persist/mmi3gplus/$f" 2>&1; }
done

sec "APP CONNECT / AA RUNTIME (read-only)"
echo "--- processes (filtered)"
pidin ar 2>/dev/null | grep -i -e aa- -e appconnect -e lsd -e j9 -e hostapd -e wpa -e dhcpd -e PSSBSS -e BTHS | sed -n '1,160p'
echo "--- /fs/tmpfs/aa files"
ls -la /fs/tmpfs/aa 2>&1
for f in aa.log aa-bt.log aa-wifi.txt; do
    [ -f "/fs/tmpfs/aa/$f" ] || continue
    echo "--- tmpaa/$f"
    cat "/fs/tmpfs/aa/$f" 2>&1
    cp "/fs/tmpfs/aa/$f" "$DUMPDIR/$f" 2>/dev/null
done
cp /mnt/efs-persist/mmi3gplus/aa-diary.log "$DUMPDIR/aa-diary.log" 2>/dev/null
cp /mnt/efs-persist/mmi3gplus/aa.conf "$DUMPDIR/aa.conf" 2>/dev/null
cp /mnt/efs-persist/mmi3gplus/start.log "$DUMPDIR/start.log" 2>/dev/null

sec "NETWORK / USB / AMI / DEVICES"
run ifconfig -a
run netstat -rn
echo "--- /dev (usb/ser/umass)"
ls -l /dev/umass* /dev/usb* /dev/io-usb/* /dev/ser* 2>&1 | sed -n '1,120p'
echo "--- /etc/ipod.cfg"
cat /etc/ipod.cfg 2>&1
echo "--- /etc/umass-enum.cfg"
cat /etc/umass-enum.cfg 2>&1
echo "--- leases"
cat /mnt/phonedb/dhcpd.uap0.leases 2>&1
echo "--- arp"
arp -an 2>&1

sec "SLOG — GEM/DataPST/WLAN/BT/USB (filtered)"
sloginfo 2>/dev/null | grep -i -e DataPST -e GEM -e WLAN -e BTHS -e HFP -e A2DP -e uap0 -e ami -e ipod -e umass -e appconnect -e mmi3gplus -e aa- | sed -n '1,260p'

sec DONE
echo "DUMP DONE $(date 2>/dev/null)"
} > "$REPORT" 2>&1

sync
echo "gem report: $REPORT"
