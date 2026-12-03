# batget-batchfile-repos

Индекс пакетов [batget](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin), менеджера пакетов banix. batget находит репозитории `*-for-pm_batget` сам; этот индекс перечисляет пакеты и переопределяет их записи: `<id>/README.md` может задать другой репозиторий, id, лицензию или любое другое поле. Формат описан в [BATGET_RND.md](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin/blob/main/BATGET_RND.md).

Каталог ниже собирается сам: после каждого релиза пакета, раз в час и при изменении переопределения. Сборку и релизы пакетов делает общая workflow [package.yml](.github/workflows/package.yml).

English: [README.md](README.md).

## system

| id | summary |
|---|---|
| [ash][] | POSIX-подобная командная оболочка для Windows на VBScript, поставляется одним самораспаковывающимся batch-файлом. |
| [banix][] | Unix-подобное окружение для Windows на batch: раскладка корня и batget, его менеджер пакетов. |
| [coreutils][] | whoami, id и uname для Windows, с опциями и сообщениями GNU. |
| [screenfetch][] | screenfetch для Windows: сводка о системе рядом с логотипом. |

## users

| id | summary |
|---|---|
| [adduser][] | adduser для Windows: создание учётной записи в стиле Debian, с вопросами и значениями по умолчанию. |
| [shadow][] | useradd и passwd для Windows, с опциями shadow-utils. |

## net

| id | summary |
|---|---|
| [iproute2][] | ip для Windows: устройства, адреса, маршруты и соседи. |
| [iptables][] | iptables для Windows: таблица filter поверх Windows Firewall. |
| [net-tools][] | ifconfig для Windows: просмотр и настройка интерфейсов по именам в стиле Linux. |
| [wireless-tools][] | iwconfig для Windows: беспроводные интерфейсы и подключение к сетям. |

## vendor

| id | summary |
|---|---|
| [asus][] | Скрипты ASUS для banix: подсветка клавиатуры ноутбуков TUF через ATKACPI, без программ ASUS. |
| [vendor][] | vendor и kbcolors для Windows: определение производителя железа и запуск его скриптов. |

## compat

| id | summary |
|---|---|
| [win][] | Команды Windows, пересобранные на batch со своими опциями и сообщениями: choice, clip, forfiles, setx, timeout, where, whoami, WMIC. |
| [winold][] | Старые команды Windows и Resource Kit, пересобранные на batch: DelProf, DELTREE, freedisk, kill, sleep, tlist, uptime и другие. |
| [winserv][] | Команды Windows Server, пересобранные на batch: netdom, oclist, ocsetup, SConfig, scregedit, ServerManagerCmd, srvinfo. |

## dev

| id | summary |
|---|---|
| [bac][] | Компилятор banix: собирает один batch-файл из команды и всех библиотек, которые она вызывает. |
| [batpak][] | Упаковщик banix: кладёт exe, com, js, vbs, ps1 и любые другие файлы в один самораспаковывающийся batch-файл, который держит их в кэше и запускает точку входа. |

## lib

| id | summary |
|---|---|
| [acct][] | Локальные учётные записи для banix: пользователи, группы, SID, домены и профили. |
| [argp][] | Разбор аргументов для команд banix: стили опций GNU и Windows, захват сырых аргументов, обработчики как метки. |
| [bdb][] | Файлы key=value для banix: загрузка и сохранение ключей по префиксу, чтение, запись, удаление. |
| [cim][] | Запросы WMI для banix: через wmic, если он есть, иначе через PowerShell. |
| [dt][] | Даты и время для banix: номера дней, календарные даты, текущее время, интервалы. |
| [ifname][] | Постоянные имена интерфейсов в стиле Linux для адаптеров Windows: eth0, wlan0, tap0, bnep0, p2p0. |

## Лицензия

MIT, см. [LICENSE.md](LICENSE.md).

[acct]: https://github.com/slnknrr-dev/acct-lib-in-batchfile-for-pm_batget
[adduser]: https://github.com/slnknrr-dev/adduser-cli-in-batchfile-for-pm_batget
[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[ash]: https://github.com/slnknrr-dev/ash-cli-in-vbscript-for-pm_batget
[asus]: https://github.com/slnknrr-dev/asus-sys-in-batchfile-for-pm_batget
[bac]: https://github.com/slnknrr-dev/bac-cli-in-batchfile-for-pm_batget
[banix]: banix/README_RU.md
[batpak]: https://github.com/slnknrr-dev/batpak-cli-in-batchfile-for-pm_batget
[bdb]: https://github.com/slnknrr-dev/bdb-lib-in-batchfile-for-pm_batget
[cim]: https://github.com/slnknrr-dev/cim-lib-in-batchfile-for-pm_batget
[coreutils]: https://github.com/slnknrr-dev/coreutils-cli-in-batchfile-for-pm_batget
[dt]: https://github.com/slnknrr-dev/dt-lib-in-batchfile-for-pm_batget
[ifname]: https://github.com/slnknrr-dev/ifname-lib-in-batchfile-for-pm_batget
[iproute2]: https://github.com/slnknrr-dev/iproute2-cli-in-batchfile-for-pm_batget
[iptables]: https://github.com/slnknrr-dev/iptables-cli-in-batchfile-for-pm_batget
[net-tools]: https://github.com/slnknrr-dev/net-tools-cli-in-batchfile-for-pm_batget
[screenfetch]: https://github.com/slnknrr-dev/screenfetch-cli-in-batchfile-for-pm_batget
[shadow]: https://github.com/slnknrr-dev/shadow-cli-in-batchfile-for-pm_batget
[vendor]: https://github.com/slnknrr-dev/vendor-cli-in-batchfile-for-pm_batget
[win]: https://github.com/slnknrr-dev/win-cli-in-batchfile-for-pm_batget
[winold]: https://github.com/slnknrr-dev/winold-cli-in-batchfile-for-pm_batget
[winserv]: https://github.com/slnknrr-dev/winserv-cli-in-batchfile-for-pm_batget
[wireless-tools]: https://github.com/slnknrr-dev/wireless-tools-cli-in-batchfile-for-pm_batget
