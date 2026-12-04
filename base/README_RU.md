# base

Повседневные команды banix одной установкой: оболочка, файлы, текст, процессы и поиск.

| field | value |
|---|---|
| kind | meta |
| version | 0.1.0 |
| category | system |
| depends | [ash][] [coreutils][] [fileutils][] [textutils][] [shellutils][] [findutils][] [procps][] [diffutils][] [man][] |
| license | MIT |

Мета-пакет: своих файлов у него нет, он ставит только пакеты, от которых зависит.

```bat
batget install base
```

MIT, см. [LICENSE.md](../LICENSE.md).

[ash]: https://github.com/slnknrr-dev/ash-cli-in-vbscript-for-pm_batget
[coreutils]: https://github.com/slnknrr-dev/coreutils-cli-in-batchfile-for-pm_batget
[fileutils]: https://github.com/slnknrr-dev/fileutils-cli-in-jscript-for-pm_batget
[textutils]: https://github.com/slnknrr-dev/textutils-cli-in-jscript-for-pm_batget
[shellutils]: https://github.com/slnknrr-dev/shellutils-cli-in-jscript-for-pm_batget
[findutils]: https://github.com/slnknrr-dev/findutils-cli-in-jscript-for-pm_batget
[procps]: https://github.com/slnknrr-dev/procps-cli-in-jscript-for-pm_batget
[diffutils]: https://github.com/slnknrr-dev/diffutils-cli-in-jscript-for-pm_batget
[man]: https://github.com/slnknrr-dev/man-cli-in-batchfile-for-pm_batget
