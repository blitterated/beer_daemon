# The Beer Daemon

## Running and testing

### s6-overlay v3+, s6-rc.d supervision

#### Build, Run, Test

Build image

```sh
./build-rcd-v3.sh
```

Optionally, clear build cache first, then build image

```sh
docker builder prune -af && ./build-rcd-v3.sh
```


Run container

```sh
docker run -it --rm beer-s6-rc /bin/bash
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


### Run as daemon container with no name

Start a container

```sh
CID=$(docker run -d --rm --env BOTTLES=3 beer-s6-rc)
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

### Run as a named daemon container

Start a container

```sh
docker run -d --rm --env BOTTLES=3 --name s6_beerdaemon beer-s6-rc
```

Use Ctrl-C to exit log tailing

```sh
docker logs --follow s6_beerdaemon
```

Stop the daemon container

```sh
docker exec s6_beerdaemon /command/s6-svscanctl -qb /run/service
```


### Run a container, bypassing s6 init

```sh
docker run -it --rm --entrypoint /bin/bash beer-s6-rc
```