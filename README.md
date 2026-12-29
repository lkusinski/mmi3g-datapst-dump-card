MMI 3G+ read-only DataPST / GEM-settings + runtime dump card (test build, 2026-12-29)
====================================================================================

WHAT IT IS
  A small offline SD-card script for Audi/VW MMI 3G+ (QNX 6.3.2, SH4) that collects,
  without changing anything on the MMI:
    - all three copies of DataPST.db (/HBpersistence, /mnt/efs-persist, /mnt/hmisql):
      .table list, full .schema, all rows of tb_intvalues / tb_stringvalues /
      tb_buffervalues / tb_arrayvalues, and raw copies of each DataPST.db file;
    - system/version info, mount list, App Connect / Android Auto runtime state and
      logs (aa.conf, aa-diary.log, start.log, /fs/tmpfs/aa/aa.log, aa-bt.log,
      aa-wifi.txt), filtered processes, network, USB/AMI devices, leases, arp,
      filtered sloginfo.

  NOTE: DataPST.db is the HMI/SQLite persistence store (GEM enable flag, media/DAB,
  etc.). The GEM's own "int/String per 3 0x..." values live in the DSI persistence
  service (Java/IPC, not a plain file) and are NOT included by a pure shell script.

  Tested on an Audi A8 D4 MMI 3G+ (HN+R_EU_AU_K0942_4, main unit 9411, QNX 6.3.2
  HB_SH7785). Nothing is written to the MMI; output goes only to the SD card.
  No SIM, no internet and no DNS are needed.

HOW TO USE
  1. Copy the contents of this folder/zip to the top level of an empty FAT32 SD card.
  2. Insert the card into SD1 in a running MMI (MMI already booted).
  3. Wait a few seconds for the result picture ("YOU MAY REMOVE THE SD CARD").
  4. Take the card out. On the card you will find:
       var/gem-<stamp>.txt              - text report
       var/gem-dump-<stamp>/            - raw DataPST.db copies and AA logs
       var/card.log                     - card run log

FILES
  copie_scr.sh            - MMI SD auto-run stub (Audi format)
  run.sh                  - shows wait/done/fail screens, calls scripts/gem_dump.sh
  scripts/gem_dump.sh     - the read-only dump script
  scripts/common/platform.sh - helper functions (getTime, variant info)
  bin/showScreen          - SH4 QNX screen image helper
  bin/sqlite3             - SH4 QNX sqlite3
  lib/wait.png, done.png, fail.png - 800x480 English screens

You may use, copy, modify and redistribute this freely, for this project and for
any other project, without conditions. No warranty; use at your own risk.


Public repository: this card is shared freely for anyone to use, copy, modify and
redistribute, in this project or any other, without conditions. No warranty.

Download the ready card: `mmi3g-datapst-dump-card-2026-12-29.zip`.
