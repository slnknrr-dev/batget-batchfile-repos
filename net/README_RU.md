# net

Сетевые команды banix одной установкой: интерфейсы, маршруты, сокеты, брандмауэр, Wi-Fi и DNS.

| field | value |
|---|---|
| kind | meta |
| version | 0.1.0 |
| category | net |
| depends | [net-tools][] [iproute2][] [iptables][] [wireless-tools][] [dnsutils][] |
| license | MIT |

Мета-пакет: своих файлов у него нет, он ставит только пакеты, от которых зависит.

```bat
batget install net
```

MIT, см. [LICENSE.md](../LICENSE.md).

[net-tools]: https://github.com/slnknrr-dev/net-tools-cli-in-batchfile-for-pm_batget
[iproute2]: https://github.com/slnknrr-dev/iproute2-cli-in-batchfile-for-pm_batget
[iptables]: https://github.com/slnknrr-dev/iptables-cli-in-batchfile-for-pm_batget
[wireless-tools]: https://github.com/slnknrr-dev/wireless-tools-cli-in-batchfile-for-pm_batget
[dnsutils]: https://github.com/slnknrr-dev/dnsutils-cli-in-jscript-for-pm_batget
