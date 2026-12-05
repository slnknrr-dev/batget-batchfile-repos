# batget-batchfile-repos

Индекс пакетов [batget](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin), менеджера пакетов banix. batget находит репозитории `*-for-pm_batget` сам; этот индекс перечисляет пакеты и переопределяет их записи: `<id>/README.md` может задать другой репозиторий, id, лицензию или любое другое поле. Формат описан в [BATGET_RND.md](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin/blob/main/BATGET_RND.md).

Каталог ниже собирается сам: после каждого релиза пакета, раз в час и при изменении переопределения. Сборку и релизы пакетов делает общая workflow [package.yml](.github/workflows/package.yml).

Пакет может быть написан на нескольких языках: репозитории `<id>-<kind>-in-<язык>-for-pm_batget` одного имени — его реализации. batget ставит исходники новейшего релиза; при равных версиях берёт batchfile, затем vbscript, jscript, powershell, пропуская то, что эта Windows не умеет запускать. Колонка «реализации» показывает все выпущенные.

English: [README.md](README.md).

## system

| id | описание | реализации |
|---|---|---|
| [acl][] | getfacl, setfacl и chown для Windows: списки доступа NTFS читаются и меняются командами Linux. | batchfile 0.1.0 |
| [archive][] | tar, zip и unzip для Windows через tar из Windows (bsdtar), с привычными опциями и сообщениями. | batchfile 0.1.0 |
| [ash][] | POSIX-подобная командная оболочка для Windows на VBScript, поставляется одним самораспаковывающимся batch-файлом. | vbscript 0.2.0 |
| [at][] | at, atq и atrm для Windows: команды, которые выполняются один раз, позже, через Планировщик заданий. | batchfile 0.1.0 |
| [banix][] | Unix-подобное окружение для Windows на batch: раскладка корня и batget, его менеджер пакетов. | batchfile 0.2.1 |
| [base][] | Повседневные команды banix одной установкой: оболочка, файлы, текст, процессы и поиск. | meta |
| [coreutils][] | whoami, id, uname, base64 и контрольные суммы md5/sha для Windows, с опциями и сообщениями GNU. | batchfile 0.2.0 |
| [cron][] | crontab для Windows: задания cron как задачи Планировщика заданий, на JScript. | jscript 0.2.1 |
| [fileutils][] | ls, cp, mv, rm, mkdir, rmdir, touch, ln, chmod, df, du, stat и realpath для Windows, с опциями и сообщениями GNU, на JScript. | jscript 0.2.1 |
| [findutils][] | find и xargs для Windows, с опциями и сообщениями GNU, на JScript. | jscript 0.2.1 |
| [journald][] | journalctl для Windows: журналы событий System и Application так, как journalctl показывает journal, на JScript. | jscript 0.1.1 |
| [logrotate][] | logrotate для Windows: ротирует, сжимает и удаляет журналы так, как сказано в конфигурации logrotate. | batchfile 0.1.0 |
| [lsof][] | lsof и fuser для Windows: какой процесс держит файл, какой слушает порт, на PowerShell. | powershell 0.1.0 |
| [man][] | man, apropos и which для Windows: описания пакетов banix и то, откуда берётся команда. | batchfile 0.1.1 |
| [procps][] | ps, kill, pkill, pgrep, pidof, free, uptime, top и watch для Windows, с опциями и выводом procps, на JScript. | jscript 0.3.0 |
| [screenfetch][] | screenfetch для Windows: сводка о системе рядом с логотипом. | batchfile 0.1.1 |
| [shellutils][] | date, env, basename, dirname, seq, sleep, printf, yes и nproc для Windows, с опциями и сообщениями GNU, на JScript. | jscript 0.2.1 |
| [sysstat][] | iostat, vmstat и sar для Windows: процессор, память, диски и сеть во времени, на JScript. | jscript 0.1.0 |
| [systemd][] | systemctl для Windows: службы так, как их показывает systemd, на batch. | batchfile 0.2.0 |
| [textutils][] | cat, grep, sed, cut, tr, sort, uniq, wc, head, tail и tee для Windows, с опциями и сообщениями GNU, на JScript. | jscript 0.3.1 |
| [util-linux][] | lsblk, lscpu, lsusb, lspci, last, mount, umount, blkid и dmesg для Windows, с опциями и выводом util-linux, на JScript. | jscript 0.2.1 |
| [winupdate][] | Windows Update из консоли: список, установка и история обновлений, на VBScript. | vbscript 0.1.0 |

## users

| id | описание | реализации |
|---|---|---|
| [adduser][] | adduser для Windows: создание учётной записи в стиле Debian, с вопросами и значениями по умолчанию. | batchfile 0.1.1 |
| [shadow][] | useradd и passwd для Windows, с опциями shadow-utils. | batchfile 0.1.1 |
| [sudo][] | sudo и su для Windows: выполнить команду от имени администратора и увидеть её вывод в той же консоли. | batchfile 0.1.0 |

## net

| id | описание | реализации |
|---|---|---|
| [dnsutils][] | host, dig и hostname для Windows, в форматах BIND и net-tools, на JScript. | jscript 0.2.1 |
| [inetutils][] | ping, traceroute, nc и wget для Windows: опции Linux поверх сетевых утилит, которые в Windows уже есть. | batchfile 0.1.0 |
| [iproute2][] | ip и ss для Windows: устройства, адреса, маршруты, соседи и сокеты. | batchfile 0.2.0 |
| [iptables][] | iptables для Windows: таблица filter поверх Windows Firewall. | batchfile 0.1.1 |
| [net][] | Сетевые команды banix одной установкой: интерфейсы, маршруты, сокеты, брандмауэр, Wi-Fi и DNS. | meta |
| [net-tools][] | ifconfig для Windows: просмотр и настройка интерфейсов по именам в стиле Linux. | batchfile 0.1.1 |
| [openssh][] | ssh-copy-id для Windows: кладёт ваш открытый ключ в `~/.ssh/authorized_keys` Unix-хоста через ssh из Windows. | batchfile 0.1.0 |
| [resolved][] | resolvectl для Windows: DNS-серверы, домены поиска и кэш Windows так, как их показывает systemd-resolved. | batchfile 0.1.0 |
| [wireless-tools][] | iwconfig для Windows: беспроводные интерфейсы и подключение к сетям. | batchfile 0.1.1 |

## vendor

| id | описание | реализации |
|---|---|---|
| [asus][] | Скрипты ASUS для banix: подсветка клавиатуры ноутбуков TUF через ATKACPI, без программ ASUS. | powershell 0.2.0 |
| [vendor][] | vendor и kbcolors для Windows: определение производителя железа и запуск его скриптов. | batchfile 0.1.2 |

## compat

| id | описание | реализации |
|---|---|---|
| [win][] | Команды Windows, пересобранные на batch со своими опциями и сообщениями: choice, clip, forfiles, setx, timeout, where, whoami, WMIC. | batchfile 0.1.1 |
| [winold][] | Старые команды Windows и Resource Kit, пересобранные на batch: DelProf, DELTREE, freedisk, kill, sleep, tlist, uptime и другие. | batchfile 0.1.1 |
| [winserv][] | Команды Windows Server, пересобранные на batch: netdom, oclist, ocsetup, SConfig, scregedit, ServerManagerCmd, srvinfo. | batchfile 0.1.1 |

## dev

| id | описание | реализации |
|---|---|---|
| [bac][] | Компилятор banix: собирает один batch-файл из команды и всех библиотек, которые она вызывает. | batchfile 0.1.1 |
| [batpak][] | Упаковщик banix: кладёт exe, com, js, vbs, ps1 и любые другие файлы в один самораспаковывающийся batch-файл, который держит их в кэше и запускает точку входа. | batchfile 0.1.2 |
| [diffutils][] | diff, cmp и patch для Windows, с опциями и сообщениями GNU, на JScript. | jscript 0.2.1 |

## lib

| id | описание | реализации |
|---|---|---|
| [acct][] | Локальные учётные записи для banix: пользователи, группы, SID, домены и профили. | batchfile 0.1.0 |
| [argp][] | Разбор аргументов для команд banix: стили опций GNU и Windows, захват сырых аргументов, обработчики как метки. | batchfile 0.1.1 |
| [bdb][] | Файлы key=value для banix: загрузка и сохранение ключей по префиксу, чтение, запись, удаление. | batchfile 0.1.0 |
| [cim][] | Запросы WMI для banix: через wmic, если он есть, иначе через PowerShell. | batchfile 0.1.0 |
| [dt][] | Даты и время для banix: номера дней, календарные даты, текущее время, интервалы. | batchfile 0.1.0 |
| [ifname][] | Постоянные имена интерфейсов в стиле Linux для адаптеров Windows: eth0, wlan0, tap0, bnep0, p2p0. | batchfile 0.1.0 |
| [jslib][] | Общая часть команд banix на JScript и сборка, которая их проверяет, тестирует и выпускает. | jscript 0.2.1 |

## Лицензия

MIT, см. [LICENSE.md](LICENSE.md).

[acct]: https://github.com/slnknrr-dev/acct-lib-in-batchfile-for-pm_batget
[acl]: https://github.com/slnknrr-dev/acl-cli-in-batchfile-for-pm_batget
[adduser]: https://github.com/slnknrr-dev/adduser-cli-in-batchfile-for-pm_batget
[archive]: https://github.com/slnknrr-dev/archive-cli-in-batchfile-for-pm_batget
[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[ash]: https://github.com/slnknrr-dev/ash-cli-in-vbscript-for-pm_batget
[asus]: https://github.com/slnknrr-dev/asus-sys-in-powershell-for-pm_batget
[at]: https://github.com/slnknrr-dev/at-cli-in-batchfile-for-pm_batget
[bac]: https://github.com/slnknrr-dev/bac-cli-in-batchfile-for-pm_batget
[banix]: banix/README_RU.md
[base]: base/README_RU.md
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
[net]: net/README_RU.md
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
