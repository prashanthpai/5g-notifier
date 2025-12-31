# 5g-notifier

Generates a notification on my Mac when my Pixel 6a mobile hotspot switches away
from 5G network.

### Setup

```sh
$ brew install terminal-notifier
```

```sh
$ adb tcpip 5555
$ netstat -nr | grep default
$ adb connect 10.126.186.89:5555
$ adb devices
```

### Run

```
➜  5g-notifier ./monitor.sh
1767174004 5G
1767174014 5G
```
