# batget-batchfile-repos

Package index of [batget](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin), the package manager of banix. batget finds `*-for-pm_batget` repositories by itself; this index lists the packages and overrides their records: `<id>/README.md` can set another repository, id, license or any other field. The format is described in [BATGET_RND.md](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin/blob/main/BATGET_RND.md).

The catalog below builds itself: after every package release, every hour, and when an override changes. Packages are checked, built and released by the shared workflow [package.yml](.github/workflows/package.yml).

A package may be written in several languages: repositories `<id>-<kind>-in-<language>-for-pm_batget` of one name are its implementations. batget installs the sources of the newest release; of equal versions it takes batchfile, then vbscript, jscript, powershell, skipping what Windows there cannot run. The implementations column lists every released one.

По-русски: [README_RU.md](README_RU.md).

## system

| id | summary | implementations |
|---|---|---|
| [acl][] | getfacl, setfacl and chown for Windows: the access lists of NTFS read and changed with the commands of Linux. | batchfile 0.1.0 |
| [archive][] | tar, zip and unzip for Windows, through the tar of Windows (bsdtar), with the options and messages people know. | batchfile 0.1.0 |
| [ash][] | A POSIX-style command shell for Windows, written in VBScript and shipped as one self-extracting batch file. | vbscript 0.2.0 |
| [at][] | at, atq and atrm for Windows: commands that run once, later, through the Task Scheduler. | batchfile 0.1.0 |
| [banix][] | A Unix-like userland for Windows, written in batch: the root layout and batget, its package manager. | batchfile 0.2.1 |
| [base][] | The everyday commands of banix in one install: a shell, files, text, processes and searching. | meta |
| [coreutils][] | whoami, id, uname, base64 and the md5/sha checksums for Windows, with GNU options and messages. | batchfile 0.2.0 |
| [cron][] | crontab for Windows: cron jobs as tasks of the Task Scheduler, written in JScript. | jscript 0.2.1 |
| [fileutils][] | ls, cp, mv, rm, mkdir, rmdir, touch, ln, chmod, df, du, stat and realpath for Windows, with GNU options and messages, written in JScript. | jscript 0.2.1 |
| [findutils][] | find and xargs for Windows, with GNU options and messages, written in JScript. | jscript 0.2.1 |
| [journald][] | journalctl for Windows: the System and Application event logs the way journalctl shows the journal, written in JScript. | jscript 0.1.1 |
| [logrotate][] | logrotate for Windows: rotates, compresses and removes log files as a logrotate configuration says. | batchfile 0.1.0 |
| [lsof][] | lsof and fuser for Windows: which process holds a file, which one listens on a port, written in PowerShell. | powershell 0.1.0 |
| [man][] | man, apropos and which for Windows: the descriptions of banix packages, and where a command comes from. | batchfile 0.1.1 |
| [procps][] | ps, kill, pkill, pgrep, pidof, free, uptime, top and watch for Windows, with the options and output of procps, written in JScript. | jscript 0.3.0 |
| [screenfetch][] | screenfetch for Windows: a system summary beside a logo. | batchfile 0.1.1 |
| [shellutils][] | date, env, basename, dirname, seq, sleep, printf, yes and nproc for Windows, with GNU options and messages, written in JScript. | jscript 0.2.1 |
| [sysstat][] | iostat, vmstat and sar for Windows: the processor, memory, disks and network over time, written in JScript. | jscript 0.1.0 |
| [systemd][] | systemctl for Windows: services the way systemd shows them, in batch. | batchfile 0.2.0 |
| [textutils][] | cat, grep, sed, cut, tr, sort, uniq, wc, head, tail and tee for Windows, with GNU options and messages, written in JScript. | jscript 0.3.1 |
| [util-linux][] | lsblk, lscpu, lsusb, lspci, last, mount, umount, blkid and dmesg for Windows, with the options and output of util-linux, written in JScript. | jscript 0.2.1 |
| [winupdate][] | Windows Update from the console: list, install and the history of updates, written in VBScript. | vbscript 0.1.0 |

## users

| id | summary | implementations |
|---|---|---|
| [adduser][] | adduser for Windows: Debian-style account creation with questions and defaults. | batchfile 0.1.1 |
| [shadow][] | useradd and passwd for Windows, with shadow-utils options. | batchfile 0.1.1 |
| [sudo][] | sudo and su for Windows: run a command as administrator and see its output in the same console. | batchfile 0.1.0 |

## net

| id | summary | implementations |
|---|---|---|
| [dnsutils][] | host, dig and hostname for Windows, in the formats of BIND and net-tools, written in JScript. | jscript 0.2.1 |
| [inetutils][] | ping, traceroute, nc and wget for Windows: the options of Linux on the network tools Windows has. | batchfile 0.1.0 |
| [iproute2][] | ip and ss for Windows: devices, addresses, routes, neighbours and sockets. | batchfile 0.2.0 |
| [iptables][] | iptables for Windows: the filter table over Windows Firewall. | batchfile 0.1.1 |
| [net][] | The network commands of banix in one install: interfaces, routes, sockets, firewall, Wi-Fi and DNS. | meta |
| [net-tools][] | ifconfig for Windows: show and configure interfaces by Linux-style names. | batchfile 0.1.1 |
| [openssh][] | ssh-copy-id for Windows: puts your public key into `~/.ssh/authorized_keys` of a Unix host, through the ssh of Windows. | batchfile 0.1.0 |
| [resolved][] | resolvectl for Windows: the DNS servers, search domains and cache of Windows, the way systemd-resolved shows them. | batchfile 0.1.0 |
| [wireless-tools][] | iwconfig for Windows: show wireless interfaces and join networks. | batchfile 0.1.1 |

## vendor

| id | summary | implementations |
|---|---|---|
| [asus][] | ASUS scripts for banix: keyboard backlight of TUF laptops through ATKACPI, no ASUS software. | powershell 0.2.0 |
| [vendor][] | vendor and kbcolors for Windows: find the hardware vendor and run its scripts. | batchfile 0.1.2 |

## compat

| id | summary | implementations |
|---|---|---|
| [win][] | Windows commands rebuilt in batch with their own options and messages: choice, clip, forfiles, setx, timeout, where, whoami, WMIC. | batchfile 0.1.1 |
| [winold][] | Old Windows and Resource Kit commands rebuilt in batch: DelProf, DELTREE, freedisk, kill, sleep, tlist, uptime and more. | batchfile 0.1.1 |
| [winserv][] | Windows Server commands rebuilt in batch: netdom, oclist, ocsetup, SConfig, scregedit, ServerManagerCmd, srvinfo. | batchfile 0.1.1 |

## dev

| id | summary | implementations |
|---|---|---|
| [bac][] | Compiler for banix: builds one batch file from a command and every library it calls. | batchfile 0.1.1 |
| [batpak][] | Packer for banix: puts exe, com, js, vbs, ps1 and any other files into one self-extracting batch file that keeps them in a cache and runs its entry. | batchfile 0.1.2 |
| [diffutils][] | diff, cmp and patch for Windows, with GNU options and messages, written in JScript. | jscript 0.2.1 |

## lib

| id | summary | implementations |
|---|---|---|
| [acct][] | Local accounts for banix: users, groups, SIDs, domains and profiles. | batchfile 0.1.0 |
| [argp][] | Argument parser for banix commands: GNU and Windows option styles, raw argument capture, handlers as labels. | batchfile 0.1.1 |
| [bdb][] | Key=value files for banix: load and save keys by prefix, get, set, delete. | batchfile 0.1.0 |
| [cim][] | WMI queries for banix: wmic where present, PowerShell otherwise. | batchfile 0.1.0 |
| [dt][] | Dates and times for banix: day numbers, civil dates, current time, spans. | batchfile 0.1.0 |
| [ifname][] | Stable Linux-style interface names for Windows adapters: eth0, wlan0, tap0, bnep0, p2p0. | batchfile 0.1.0 |
| [jslib][] | The common part of the banix commands written in JScript, and the build that checks, tests and releases them. | jscript 0.2.1 |

## License

MIT, see [LICENSE.md](LICENSE.md).

[acct]: https://github.com/slnknrr-dev/acct-lib-in-batchfile-for-pm_batget
[acl]: https://github.com/slnknrr-dev/acl-cli-in-batchfile-for-pm_batget
[adduser]: https://github.com/slnknrr-dev/adduser-cli-in-batchfile-for-pm_batget
[archive]: https://github.com/slnknrr-dev/archive-cli-in-batchfile-for-pm_batget
[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[ash]: https://github.com/slnknrr-dev/ash-cli-in-vbscript-for-pm_batget
[asus]: https://github.com/slnknrr-dev/asus-sys-in-powershell-for-pm_batget
[at]: https://github.com/slnknrr-dev/at-cli-in-batchfile-for-pm_batget
[bac]: https://github.com/slnknrr-dev/bac-cli-in-batchfile-for-pm_batget
[banix]: banix/README.md
[base]: base/README.md
[batpak]: https://github.com/slnknrr-dev/batpak-cli-in-batchfile-for-pm_batget
[bdb]: https://github.com/slnknrr-dev/bdb-lib-in-batchfile-for-pm_batget
[cim]: https://github.com/slnknrr-dev/cim-lib-in-batchfile-for-pm_batget
[coreutils]: https://github.com/slnknrr-dev/coreutils-cli-in-batchfile-for-pm_batget
[cron]: https://github.com/slnknrr-dev/cron-cli-in-jscript-for-pm_batget
[diffutils]: https://github.com/slnknrr-dev/diffutils-cli-in-jscript-for-pm_batget
[dnsutils]: https://github.com/slnknrr-dev/dnsutils-cli-in-jscript-for-pm_batget
[dt]: https://github.com/slnknrr-dev/dt-lib-in-batchfile-for-pm_batget
[fileutils]: https://github.com/slnknrr-dev/fileutils-cli-in-jscript-for-pm_batget
[findutils]: https://github.com/slnknrr-dev/findutils-cli-in-jscript-for-pm_batget
[ifname]: https://github.com/slnknrr-dev/ifname-lib-in-batchfile-for-pm_batget
[inetutils]: https://github.com/slnknrr-dev/inetutils-cli-in-batchfile-for-pm_batget
[iproute2]: https://github.com/slnknrr-dev/iproute2-cli-in-batchfile-for-pm_batget
[iptables]: https://github.com/slnknrr-dev/iptables-cli-in-batchfile-for-pm_batget
[journald]: https://github.com/slnknrr-dev/journald-cli-in-jscript-for-pm_batget
[jslib]: https://github.com/slnknrr-dev/jslib-lib-in-jscript-for-pm_batget
[logrotate]: https://github.com/slnknrr-dev/logrotate-cli-in-batchfile-for-pm_batget
[lsof]: https://github.com/slnknrr-dev/lsof-cli-in-powershell-for-pm_batget
[man]: https://github.com/slnknrr-dev/man-cli-in-batchfile-for-pm_batget
[net]: net/README.md
[net-tools]: https://github.com/slnknrr-dev/net-tools-cli-in-batchfile-for-pm_batget
[openssh]: https://github.com/slnknrr-dev/openssh-cli-in-batchfile-for-pm_batget
[procps]: https://github.com/slnknrr-dev/procps-cli-in-jscript-for-pm_batget
[resolved]: https://github.com/slnknrr-dev/resolved-cli-in-batchfile-for-pm_batget
[screenfetch]: https://github.com/slnknrr-dev/screenfetch-cli-in-batchfile-for-pm_batget
[shadow]: https://github.com/slnknrr-dev/shadow-cli-in-batchfile-for-pm_batget
[shellutils]: https://github.com/slnknrr-dev/shellutils-cli-in-jscript-for-pm_batget
[sudo]: https://github.com/slnknrr-dev/sudo-cli-in-batchfile-for-pm_batget
[sysstat]: https://github.com/slnknrr-dev/sysstat-cli-in-jscript-for-pm_batget
[systemd]: https://github.com/slnknrr-dev/systemd-cli-in-batchfile-for-pm_batget
[textutils]: https://github.com/slnknrr-dev/textutils-cli-in-jscript-for-pm_batget
[util-linux]: https://github.com/slnknrr-dev/util-linux-cli-in-jscript-for-pm_batget
[vendor]: https://github.com/slnknrr-dev/vendor-cli-in-batchfile-for-pm_batget
[win]: https://github.com/slnknrr-dev/win-cli-in-batchfile-for-pm_batget
[winold]: https://github.com/slnknrr-dev/winold-cli-in-batchfile-for-pm_batget
[winserv]: https://github.com/slnknrr-dev/winserv-cli-in-batchfile-for-pm_batget
[winupdate]: https://github.com/slnknrr-dev/winupdate-cli-in-vbscript-for-pm_batget
[wireless-tools]: https://github.com/slnknrr-dev/wireless-tools-cli-in-batchfile-for-pm_batget
