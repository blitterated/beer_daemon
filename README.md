# The Beer Daemon

## Running and testing


### s6-overlay v3+, s6-rc.d supervision


#### Build, Run, Test

Build image

```sh
./build-v3.sh
```

Optionally, clear build cache first, then build image

```sh
docker builder prune -af && ./build-v3.sh
```

Run container

```sh
docker run -it --rm beer-v3 /bin/bash
```

Stop beer service

```sh
s6-rc -d change beer
```

Restart beer service

```sh
s6-rc -u change beer
```

Exit container quickly, bypassing s6 shutdown (testing `--rm` containers only)

```sh
s6-svscanctl -qb /run/service
```


#### Run as daemon container

Start a container

```sh
CID=$(docker run -d --rm --env BOTTLES=3 beer-v3)
```

Use Ctrl-C to exit log tailing

```sh
docker logs --follow $CID
```

Stop the daemon container

```sh
docker stop $CID
```

Stop container quickly

```sh
docker exec $CID /command/s6-svscanctl -qb /run/service
```

Run a container, bypassing s6 init

```sh
docker run -it --rm --entrypoint /bin/bash beer-v3
```


### s6-overlay v3+, services.d supervision

This is considered a legacy approach starting with s6-overlay version 3.

#### Build, Run, Test

Build image

```sh
./build-v3-legacy.sh
```

Optionally, clear build cache first, then build image

```sh
docker builder prune -af && ./build-v3-legacy.sh
```

Run container

```sh
docker run -it --rm beer-v3-legacy /bin/bash
```

Stop beer service

```sh
s6-rc -d change legacy-services
```

Restart beer service

```sh
s6-rc -u change legacy-services
```

Exit container quickly, bypassing s6 shutdown (testing `--rm` containers only)

```sh
s6-svscanctl -qb /run/service
```


#### Run as daemon container

Start a container

```sh
CID=$(docker run -d --rm --env BOTTLES=3 beer-v3-legacy)
```

Use Ctrl-C to exit log tailing

```sh
docker logs --follow $CID
```

Stop the daemon container

```sh
docker stop $CID
```

Stop container quickly

```sh
docker exec $CID /command/s6-svscanctl -qb /run/service
```


Run a container, bypassing s6 init

```sh
docker run -it --rm --entrypoint /bin/bash beer-v3-legacy
```


### s6-overlay v2, services.d supervision


#### Build, Run, Test

Build image

```sh
./build-v2.sh
```

Optionally, clear build cache first, then build image

```sh
docker builder prune -af && ./build-v2.sh
```

Run container

```sh
docker run -it --rm beer-v2 /bin/bash
```

Stop beer service

```sh
s6-svc -Ot /var/run/s6/services/beer/
```

Restart beer service

```sh
s6-svc -u /var/run/s6/services/beer/
```

Exit container quickly, bypassing s6 shutdown (testing `--rm` containers only)

```sh
s6-svscanctl -qb /run/service
```


#### Run as daemon container

Start a container

```sh
CID=$(docker run -d --rm --env BOTTLES=3 beer-v2)
```

Use Ctrl-C to exit log tailing

```sh
docker logs --follow $CID
```

Stop the daemon container

```sh
docker stop $CID
```

Stop container quickly

```sh
docker exec $CID /command/s6-svscanctl -qb /run/service
```


Run a container, bypassing s6 init

```sh
docker run -it --rm --entrypoint /bin/bash beer-v2
```


## Tarball version, differences, and availability

Table is current as of 3.1.6.0. Versions lower than 2.0.0.0 are not considered.

|           Version            | arch | noarch | versioned | compression |
| ---------------------------- |:----:|:------:|:---------:|:-----------:|
| >= 3.1.0.0                   |   T  |    T   |     F     |      xz     |
| >  3.0.0.2-1 && < 3.1.0.0    |   T  |    T   |     T     |      xz     |
| =  3.0.0.2-1                 |   F  |    F   |           |             |
| >  3.0.0.0 && < 3.0.0.2-1    |   T  |    T   |     T     |      xz     |
| =  3.0.0.0                   |   F  |    F   |           |             |
| <  3.0.0.0                   |   T  |    F   |     F     |      gz     |

Table key:

|   Field     | Description |
| ----------- | ----------- |
| Version     | Conditions to match a version to the following characteristics |
| arch        | Matching release has an architecture specific tarball          |
| noarch      | Matching release also has an non-architecture specific tarball |
| versioned   | The release's tarballs have the version in their filenames     |
| compression | The compression used for the release's tarballs                |


## Build clean and run

v2 s6-overlay

```sh
docker builder prune -af && ./build-v2.sh
docker run -it --rm beer-v2 /bin/bash
```

v3 s6-overlay legacy

```sh
docker builder prune -af && ./build-v3-legacy.sh
docker run -it --rm beer-v3-legacy /bin/bash
```

v3 s6-overlay

```sh
docker builder prune -af && ./build-v3.sh
docker run -it --rm beer-v3 /bin/bash
```