# Docker and s6 Cribsheet

```sh
docker rmi $(docker images -qf "dangling=true")
docker image prune
```

```sh
docker builder prune -a
```

```sh
s6-svc -Ot /etc/s6-overlay/s6-rc.d/beer/
```



## Source Directory

1. Create a source directory.
1. Tell s6 about the source directory.
1. Compile the source directory.

[Example source directory](https://github.com/skarnet/s6-rc)



```sh
docker run -d --name s6_test s6_ovrly
docker run -d --rm --env BOTTLES=3 s6_beer
```

```sh
docker run -d --rm --env BOTTLES=3 --name s6_beerdaemon s6_beer
docker logs --follow s6_beerdaemon
docker stop s6_beerdaemon
```

```sh
docker rmi $(docker images -qf "dangling=true")
```

```sh
/etc/services.d/beer/ copied to /var/run/s6/services/beer/
s6-svc -O /var/run/s6/services/beer/
s6-svc -t /var/run/s6/services/beer/
```


## Installing s6-overlay 3.x

```sh
apt install -y curl
apt install xz-utils

S6_OVERLAY_VERSION=3.0.0.2
curl -OL https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}/s6-overlay-noarch-${S6_OVERLAY_VERSION}.tar.xz
tar -C / -Jxpf ./s6-overlay-noarch-${S6_OVERLAY_VERSION}.tar.xz

curl -OL https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}/s6-overlay-x86_64-${S6_OVERLAY_VERSION}.tar.xz
tar -C / -Jxpf ./s6-overlay-x86_64-${S6_OVERLAY_VERSION}.tar.xz
```

Error due to 3.x specifically ignoring the PATH var now

```sh
~/src/docker-beer: docker run -it --rm s6_beer /bin/bash
s6-rc-compile: fatal: unable to find a run script in /etc/s6-overlay/s6-rc.d/beer/run
```


## Upgrading from s6 2.2.0.3 to 3.0.0.2

### Notable Changes

* `s6-rc.d` is a new method for running services in 3.x.
* No more installer. You have to download `noarch` and an architecture specific tar ball.
* Tarball is compressed with `xz`.

### Changes to with-contenv

* `/usr/bin/with-contenv` has NOT been visible.
* `/command/with-contenv` has been visible

Use either of these:

* POSIX portable

    ```sh
    /command/with-contenv execlineb
    ```

* Linux specific, but works with both 2.x and 3.x versions of s6.

    ```sh
    /usr/bin/env -S with-contenv execlineb
    ```


## Troubleshooting

### Troubleshooting s6-overlay 3 legacy services (services.d)

```sh
cat /etc/s6-overlay/config/global_path
```

```sh
sed '$ s|$|:/opt/beer/|' /etc/s6-overlay/config/global_path
```

```sh
s6-rc -d change legacy-services
```

```sh
s6-rc -u change legacy-services
```

```sh
ls /run/s6/legacy-services/beer/
```

```sh
sh /run/s6/legacy-services/beer/run
```

```sh
with-contenv env
with-contenv sh /run/s6/legacy-services/beer/finish
with-contenv sh /run/s6/legacy-services/beer/run
```

```sh
cat /opt/beer/beer.sh
```

```text
#!/bin/sh
...
```

```sh
cat /run/s6/legacy-services/beer/run
```

```text
#!/usr/bin/env -S with-contenv execlineb
```

```sh
/opt/beer/beer.sh
```


| Result | Command                                                                   | Issues                                                                       |
| ------ | ------------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| FAIL   | `/run/s6/legacy-services/beer/run`                                        | bash error: `/run/s6/legacy-services/beer/run: Permission denied`            |
| PASS   | `with-contenv /opt/beer/beer.sh`                                          | &nbsp;                                                                       |
| PASS   | `with-contenv sh /run/s6/legacy-services/beer/run`                        | &nbsp;                                                                       |
| PASS   | `/usr/bin/env -S with-contenv execlineb /run/s6/legacy-services/beer/run` | &nbsp;                                                                       |
| FAIL   | `/usr/bin/env -S execlineb /run/s6/legacy-services/beer/run`              | Doesn't see $BOTTLES environment variable                                    |
| FAIL   | `/usr/bin/env -S with-contenv execlineb /opt/beer/beer.sh`                | `execlineb: fatal: unable to exec errcho: No such file or directory`         |
| PASS   | `/usr/bin/env -S with-contenv sh /opt/beer/beer.sh`                       | &nbsp;                                                                       |
| FAIL   | `/usr/bin/env -S with-contenv execlineb sh /opt/beer/beer.sh`             | `execlineb: fatal: unable to open sh for reading: No such file or directory` |


```text
FAIL: bash: /run/s6/legacy-services/beer/run: Permission denied
                                        ^
I should've paid more attention to this |
```


Watch out for execute permissions:

```sh
s6-rc -u change legacy-services
```

```text
services-up: info: copying legacy longrun beer (no readiness notification)
s6-supervise beer (child): fatal: unable to exec run: Permission denied
s6-supervise beer: warning: unable to spawn ./run - waiting 10 seconds
```

Duh, it needed chmod +x on run and finish. Found this out while running it directly in the container.

```text
root@d57363b9e5ca:/# sh
# /run/s6/legacy-services/beer/run
sh: 1: /run/s6/legacy-services/beer/run: Permission denied
```


### Troubleshooting s6-rc.d

```sh
ls /run/s6/db/servicedirs/beer/
sh /run/s6/db/servicedirs/beer/run
```

[Gentoo wiki: s6-rc](https://wiki.gentoo.org/wiki/S6-rc)

```sh
ls /run/s6-rc
```

```text
lrwxrwxrwx 1 root root 23 Feb  2 04:08 /run/s6-rc -> s6-rc:s6-rc-init:Jgloke
```


Unlike s6-rc-db, which operates exclusively on a compiled database, s6-rc operates on the live state directory.
Therefore, it has knowledge of not only the associated database, but also of service states.
The live state directory is `/run/s6-rc` by default, but a different one can be used by passing an `-l` option to s6-rc
with the directory's pathname (absoulte or relative to s6-rc's working directory).
s6-rc-db can be used both with live and non-live databases, but in the latter case, the database's pathname
has to be specified with a `-c` option.

```sh
s6-rc-db -c /run/s6/db list all
```

```sh
s6-rc -a list
```

```text
s6rc-oneshot-runner
beer
fix-attrs
legacy-cont-init
legacy-services
```

```sh
s6-rc -d list
```

```text
s6rc-oneshot-runner
s6rc-fdholder
beer
fix-attrs
legacy-cont-init
legacy-services
```

```sh
s6-rc -d change beer
```

```sh
s6-rc -u change beer
```


## Services

### Services the old services.d way

Contents of `/etc/cont-init.d/myapp-log-prepare`:

```sh
#!/bin/sh -e
mkdir -p /var/log/myapp
chown nobody:nogroup /var/log/myapp
chmod 02755 /var/log/myapp
```

Contents of `/etc/services.d/myapp/run`:

```sh
#!/bin/sh
exec 2>&1
exec mydaemon-in-the-foreground-and-logging-to-stderr
```

Contents of `/etc/services.d/myapp/log/run`:

```sh
#!/bin/sh
exec logutil-service /var/log/myapp
```


### Services the new s6-rc.d way

Contents of `/etc/s6-overlay/s6-rc.d/myapp-log-prepare/type`:

```sh
oneshot
```

Contents of `/etc/s6-overlay/s6-rc.d/myapp-log-prepare/up`:

```sh
if { mkdir -p /var/log/myapp }
if { chown nobody:nogroup /var/log/myapp }
chmod 02755 /var/log/myapp
```

Contents of `/etc/s6-overlay/s6-rc.d/myapp/type`:

```sh
longrun
```

Contents of `/etc/s6-overlay/s6-rc.d/myapp/run`:

```sh
#!/bin/sh
exec 2>&1
exec mydaemon-in-the-foreground-and-logging-to-stderr
```

Contents of `/etc/s6-overlay/s6-rc.d/myapp/producer-for`:

```sh
myapp-log
```

Contents of `/etc/s6-overlay/s6-rc.d/myapp-log/type`:

```sh
oneshot
```

Contents of `/etc/s6-overlay/s6-rc.d/myapp-log/run`:

```sh
#!/bin/sh
exec logutil-service /var/log/myapp
```

Contents of `/etc/s6-overlay/s6-rc.d/myapp-log/consumer-for`:

```sh
myapp
```

Contents of `/etc/s6-overlay/s6-rc.d/myapp-log/dependencies`:

```sh
myapp-log-prepare
```

Contents of `/etc/s6-overlay/s6-rc.d/myapp-log/pipeline-name`:

```sh
myapp-pipeline
```

Contents of `/etc/s6-overlay/s6-rc.d/user/contents.d/myapp-pipeline`:

```text
<empty>
```


## Example of Dockerfile for running s6 3.x

```dockerfile
FROM ubuntu

RUN apt update && apt --yes upgrade && \
    apt install --yes tar xz-utils

ARG S6_OVERLAY_VERSION=3.0.0.2

ADD https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}/s6-overlay-noarch-${S6_OVERLAY_VERSION}.tar.xz /tmp
RUN tar -C / -Jxpf /tmp/s6-overlay-noarch-${S6_OVERLAY_VERSION}.tar.xz
ADD https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}/s6-overlay-x86_64-${S6_OVERLAY_VERSION}.tar.xz /tmp
RUN tar -C / -Jxpf /tmp/s6-overlay-x86_64-${S6_OVERLAY_VERSION}.tar.xz

COPY run /etc/services.d/beer/run
COPY finish /etc/services.d/beer/finish
COPY beer.sh /opt/beer/beer.sh

RUN chmod +x /etc/services.d/beer/run && \
    chmod +x /etc/services.d/beer/finish

RUN sed -i '$ s|$|:/opt/beer/|' \
    /etc/s6-overlay/config/global_path


ENV BOTTLES=20

ENTRYPOINT ["/init"]
```
