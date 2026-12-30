# Changes in the `el-choco/docker-flarum` Fork

**Date:** December 30, 2026  
**Based on:** `crazy-max/docker-flarum`

## 1. Flarum Update

- Updated Flarum from 2.0.2 to 2.1.0, then to 2.1.1 and **2.1.2**.
- Flarum 2.1.2 fixes an XSS vulnerability affecting earlier releases, including 2.1.1 ([security advisory](https://github.com/flarum/framework/security/advisories/GHSA-42q4-gq63-878r)). Upgrading is recommended.
- The 2.1.2 release also includes a mobile header logo option, improved Extension Manager library support, a composer preview that no longer requires XSLT, and further bug fixes. See the [upstream changelog](https://github.com/flarum/framework/blob/v2.1.2/CHANGELOG.md). After upgrading, run `php flarum cache:clear`.
- The Dockerfile pins the current Flarum version. The [Portainer example](examples/portainer/compose.yml) uses the matching image.

## 2. Streaming Support

- Disabled PHP output buffering.
- Disabled PHP Zlib compression.
- Disabled Nginx FastCGI buffering.
- Added forwarding of the `X-Accel-Buffering` header.
- Added `postpone_output 0`.

## 3. Fresh Installation Fixes

- Fixed an installation issue caused by the default password being too short for Flarum 2.1.
- Introduced configurable administrator credentials.
- Added Docker Secrets support for the administrator password.
- Existing installations remain unaffected.

## 4. Scheduler and database queue

- Added a Portainer-compatible Docker Compose template with a dedicated cron container.
- The scheduler runs every minute.
- Added `FLARUM_QUEUE_DRIVER` support in 2.1.1 and retained it in 2.1.2. The [Portainer example](examples/portainer/compose.yml) enables the [database queue](#database-queue) for both services.
- Added a health check for the Flarum container.
- Flarum 2.1.2 includes the upstream dependency fix for the scheduler's `schedule:finish` command.

## 5. GitHub Actions and Docker Hub

- GitHub Actions checks Packagist for stable `flarum/core` releases every six hours at 00:17, 06:17, 12:17 and 18:17 UTC. Only numeric X.Y.Z releases qualify. A scheduled check with no newer release skips testing and publishing.
- The installation, streaming, cron and extension tests must pass before publishing. After a successful automatic release the bot updates the Dockerfile and Portainer example on `master`. Keep Actions enabled and allow the workflow to push those files.
- Run **Build and Push Flarum Docker Image** manually on `master` to rebuild the pinned version. To deploy a new version, update both the web and cron image tags in your own stack. This workflow does not change running containers.
- Added support for AMD64 and ARM64 architectures.
- Automated publishing to Docker Hub under `paquele/flarum`.
- Added version-specific tags and the `latest` tag. The current published release is `paquele/flarum:2.1.2`, also available as `paquele/flarum:latest`.
- Integrated build caching.

## 6. Testing and Documentation

- Updated installation tests for Flarum 2.1.
- Added an automated streaming test.
- Updated the README.
- [Build #10](https://github.com/el-choco/docker-flarum/actions/runs/52721372060) passed and published the [queue update](https://github.com/el-choco/docker-flarum/commit/e44fe0090f6c09db4236e53581fd1d8ee1a76443) on December 30, 2026. A live deployment confirmed that the scheduler ran `queue:work` successfully and the “Jobs run while visitors wait” warning disappeared.
- [Build #12](https://github.com/el-choco/docker-flarum/actions/runs/52772230917) passed the automated tests and published the [Flarum 2.1.2 update](https://github.com/el-choco/docker-flarum/commit/39907e0e0925d9f859fdf17a6a59c3b0e2e8f7e3) on December 30, 2026. Both Docker Hub tags, `2.1.2` and `latest`, were verified for AMD64 and ARM64.

---

**Compatibility with existing CrazyMax data directories and Docker volumes has been maintained.**

- [GitHub Repository](https://github.com/el-choco/docker-flarum)
- [Docker Hub](https://hub.docker.com/r/paquele/flarum)
- [Changes in Pull Request #1](https://github.com/el-choco/docker-flarum/pull/1)


---

<p align="center"><a href="https://github.com/crazy-max/docker-flarum" target="_blank"><img height="128" src="https://raw.githubusercontent.com/crazy-max/docker-flarum/master/.github/docker-flarum.jpg"></a></p>

<p align="center">
  <a href="https://hub.docker.com/r/crazymax/flarum/tags?page=1&ordering=last_updated"><img src="https://img.shields.io/github/v/tag/crazy-max/docker-flarum?label=version&style=flat-square" alt="Latest Version"></a>
  <a href="https://github.com/crazy-max/docker-flarum/actions?workflow=build"><img src="https://img.shields.io/github/actions/workflow/status/crazy-max/docker-flarum/build.yml?branch=master&label=build&logo=github&style=flat-square" alt="Build Status"></a>
  <a href="https://hub.docker.com/r/crazymax/flarum/"><img src="https://img.shields.io/docker/stars/crazymax/flarum.svg?style=flat-square&logo=docker" alt="Docker Stars"></a>
  <a href="https://hub.docker.com/r/crazymax/flarum/"><img src="https://img.shields.io/docker/pulls/crazymax/flarum.svg?style=flat-square&logo=docker" alt="Docker Pulls"></a>
  <br /><a href="https://github.com/sponsors/crazy-max"><img src="https://img.shields.io/badge/sponsor-crazy--max-181717.svg?logo=github&style=flat-square" alt="Become a sponsor"></a>
  <a href="https://www.paypal.me/crazyws"><img src="https://img.shields.io/badge/donate-paypal-00457c.svg?logo=paypal&style=flat-square" alt="Donate Paypal"></a>
</p>

## About

Docker image for [Flarum](https://flarum.org/), the next-generation forum
software that makes online discussion fun.

> [!TIP] 
> Want to be notified of new releases? Check out 🔔 [Diun (Docker Image Update Notifier)](https://github.com/crazy-max/diun)
> project!

___

* [Features](#features)
* [Build locally](#build-locally)
* [Image](#image)
* [Environment variables](#environment-variables)
  * [General](#general)
  * [Flarum](#flarum)
  * [Sidecar cron](#sidecar-cron)
  * [Database](#database)
* [Volumes](#volumes)
* [Ports](#ports)
* [Usage](#usage)
  * [Docker Compose](#docker-compose)
  * [Command line](#command-line)
* [Upgrade](#upgrade)
* [Notes](#notes)
  * [First launch](#first-launch)
  * [Scheduler](#scheduler)
  * [Database queue](#database-queue)
  * [Manage extensions](#manage-extensions)
  * [Sending mails with SMTP](#sending-mails-with-smtp)
* [Contributing](#contributing)
* [License](#license)

## Features

* Run as non-root user
* Multi-platform image
* Cron tasks to run the Flarum scheduler as a "sidecar" container
* Native [s6-overlay v3](https://github.com/just-containers/s6-overlay/) services
* [msmtpd SMTP relay](https://github.com/crazy-max/docker-msmtpd) image to send emails
* [Traefik](https://github.com/containous/traefik-library-image) as reverse proxy and creation/renewal of Let's Encrypt certificates (see [this template](examples/traefik))

## Build locally

```shell
git clone https://github.com/crazy-max/docker-flarum.git
cd docker-flarum

# Build image and output to docker (default)
docker buildx bake

# Build multi-platform image
docker buildx bake image-all
```

## Image

This fork publishes [`paquele/flarum`](https://hub.docker.com/r/paquele/flarum) for `linux/amd64` and `linux/arm64`. Use the same tag for the web and cron services. Choose a version tag such as `2.1.1` to stay on that Flarum release, or `latest` to follow new releases.

## Environment variables

### General

* `TZ`: The timezone assigned to the container (default `UTC`)
* `PUID`: Flarum user id (default `1000`)
* `PGID`: Flarum group id (default `1000`)
* `MEMORY_LIMIT`: PHP memory limit (default `256M`)
* `UPLOAD_MAX_SIZE`: Upload max size (default `16M`)
* `NGINX_WORKER_PROCESSES`: Number of Nginx worker processes (default `auto`)
* `CLEAR_ENV`: Clear environment in FPM workers (default `yes`)
* `OPCACHE_MEM_SIZE`: PHP OpCache memory consumption (default `128`)
* `LISTEN_IPV6`: Enable IPv6 for Nginx (default `true`)
* `REAL_IP_FROM`: Trusted addresses that are known to send correct replacement addresses (default `0.0.0.0/32`)
* `REAL_IP_HEADER`: Request header field whose value will be used to replace the client address (default `X-Forwarded-For`)
* `LOG_IP_VAR`: Use another variable to retrieve the remote IP address for access [log_format](http://nginx.org/en/docs/http/ngx_http_log_module.html#log_format) on Nginx. (default `remote_addr`)

### Flarum

* `FLARUM_QUEUE_DRIVER`: Selects `sync` or `database`. The image defaults to `sync` when unset or empty. Any other non-empty value stops startup. See [Database queue](#database-queue).
* `FLARUM_DEBUG`: Enables or disables debug mode, used to troubleshoot issues (default `false`)
* `FLARUM_BASE_URL`: The URL to your Flarum installation **required**
* `FLARUM_FORUM_TITLE`: Flarum forum title, only used during first installation (default `Flarum Dockerized`)
* `FLARUM_API_PATH`: Flarum api path (default `api`)
* `FLARUM_ADMIN_PATH`: Flarum admin path (default `admin`)
* `FLARUM_POWEREDBY_HEADER`: Set Flarum's `X-Powered-By` header (default `true`)
* `FLARUM_REFERRER_POLICY`: Referrer policy (default `same-origin`)
* `FLARUM_COOKIE_SAMESITE`: Set `SameSite` attribute of `Set-Cookie` (default `lax`)
* `FLARUM_ANNOUNCEMENTS_DISABLED`: Disable Flarum announcements on the admin dashboard (default `false`)

### Sidecar cron

The following environment variables are only used if you run the container as
["sidecar" cron mode](#scheduler):

* `SIDECAR_CRON`: Set to `1` to enable sidecar cron mode (default `0`)
* `CRON_SCHEDULE`: Periodically execute Flarum scheduler (default `* * * * *`)

### Database

* `DB_HOST`: MySQL database hostname / IP address **required**
* `DB_PORT`: MySQL database port (default `3306`)
* `DB_NAME`: MySQL database name (default `flarum`)
* `DB_USER`: MySQL user (default `flarum`)
* `DB_PASSWORD`: MySQL password
* `DB_PREFIX`: MySQL database prefix (default `flarum_`)
* `DB_NOPREFIX`: Enforce no prefix for the MySQL database (default `false`)
* `DB_TIMEOUT`: Time in seconds after which we stop trying to reach the MySQL server (useful for clusters, default `60`)

> [!NOTE]
> `DB_USER_FILE` and `DB_PASSWORD_FILE` can be used to fill in the value from a
> file, especially for Docker's secrets feature.

## Volumes

* `/data`: Contains assets, extensions and storage

> [!WARNING]
> Note that the volume should be owned by the user/group with the specified
> `PUID` and `PGID`. If you don't give the volume correct permissions, the
> container may not start.

## Ports

* `8000`: HTTP port

## Usage

### Docker Compose

Docker compose is the recommended way to run this image. You can use the following
[docker compose template](examples/compose/compose.yml), then run the container:

```bash
docker compose up -d
docker compose logs -f
```

### Command line

You can also use the following minimal command:

```bash
docker run -d -p 8000:8000 --name flarum \
  -v $(pwd)/data:/data \
  -e "DB_HOST=db" \
  -e "FLARUM_BASE_URL=http://127.0.0.1:8000" \
  paquele/flarum:latest
```

> [!WARNING]
> `db` must be a running MySQL instance

## Upgrade

You can upgrade Flarum automatically through the UI, it works well. But I
recommend to recreate the container whenever I push an update:

```bash
docker compose pull
docker compose up -d
```

## Notes

### First launch

For an empty database set `FLARUM_ADMIN_PASSWORD_FILE` to a mounted secret
or set `FLARUM_ADMIN_PASSWORD` (minimum eight characters). Use one only.
Optional: `FLARUM_ADMIN_USERNAME` (default `flarum`) and `FLARUM_ADMIN_EMAIL`
(default `flarum@flarum.docker`). Set a real email address for account recovery.
Remove these variables after setup. Existing accounts are never reset by these
settings. Never use the CI test password in production.

See [Portainer example](examples/portainer/compose.yml) for an existing forum
with one scheduler. Keep your existing database settings, volumes and image tag.
Disable other scheduled invocations of `schedule:run` for the same forum.

### Scheduler

Flarum scheduled tasks can be run with a "sidecar" container like in the
[compose file](examples/compose/compose.yml). The sidecar uses the same image,
database environment, and `/data` volume as the main `flarum` service, but only
runs cron:

```bash
docker run -d --name flarum_cron \
  -v $(pwd)/data:/data \
  -e "DB_HOST=db" \
  -e "DB_NAME=flarum" \
  -e "DB_USER=flarum" \
  -e "DB_PASSWORD=flarum" \
  -e "FLARUM_BASE_URL=http://127.0.0.1:8000" \
  -e "SIDECAR_CRON=1" \
  paquele/flarum:latest
```

Run only one cron sidecar per Flarum installation. The default
`CRON_SCHEDULE` runs `php flarum schedule:run` every minute.

### Database queue

With `sync`, visitors wait for jobs such as notification emails to finish before the page loads. With `database`, Flarum stores jobs in the forum database. The existing [scheduler](#scheduler) starts the worker every minute, so jobs may wait until the next run. This setup requires no Redis server or additional worker container.

The [Portainer example](examples/portainer/compose.yml) defaults to `database` through its shared environment block. Existing stacks keep using `sync` until you enable the queue. The startup script regenerates `config.php` in each container, so configure the driver in Compose.

#### Enable the queue in an existing Portainer stack

1. Add this line under `environment` in **both** `flarum` and `cron`. If both services inherit a shared environment block, add it there once.

   ```yaml
   FLARUM_QUEUE_DRIVER: database
   ```

2. Keep `CRON_SCHEDULE: "* * * * *"` on the cron service. Use the same database and image tag for both services.
3. Select **Update the stack**, enable **Re-pull image and redeploy**, and confirm. The queue update reused the existing `paquele/flarum:2.1.1` and `paquele/flarum:latest` tags. The forum may briefly return HTTP 502 while the web container starts.
4. After the first scheduler run, check that the dashboard shows an active scheduler and `database` as the queue driver. Look for `queue:work` followed by `DONE` in the cron logs. Check the dashboard for pending and failed jobs.

**Switching back to sync** — Let pending jobs finish first. Set `FLARUM_QUEUE_DRIVER: sync` on both services and redeploy. Switching drivers leaves any remaining jobs in the database.

### Manage extensions

This image does not persist `/opt/flarum/composer.json`, `composer.lock`, or
`vendor`. Instead, additional direct Composer requirements are persisted in
`/data/extensions/list` and reinstalled when the container starts.

Extensions installed or removed through Flarum's Extension Manager are
synchronized to `/data/extensions/list` automatically. You can also manage
[Flarum extensions](https://docs.flarum.org/extensions/) from the command line
using the helper script included with this image:

```shell
docker compose exec flarum extension require <package> [<package> ...]
```

If no version constraint is provided, the helper requires `<package>:*`, which
matches Flarum's recommendation for extensions that should track the latest
version compatible with the installed Flarum core.

To remove one or more extensions:

```shell
docker compose exec flarum extension remove <package> [<package> ...]
```

If you run Composer manually with scripts disabled, synchronize the persisted
extension list afterwards:

```shell
docker compose exec flarum extension sync
```

To list all extensions:

```shell
docker compose exec flarum extension list
```

Example with [`fof/upload`](https://extiverse.com/extension/fof/upload) extension:

```shell
$ docker compose exec flarum extension require fof/upload
$ docker compose exec flarum extension list
fof/upload:*
```

### Sending mails with SMTP

You can use our SMTP relay `msmtpd` service published on port `2500` and
declared in our [`compose.yml`](examples/compose/compose.yml):

![](.github/smtp-settings.png)

## Contributing

Want to contribute? Awesome! The most basic way to show your support is to star
the project, or to raise issues. You can also support this project by [**becoming a sponsor on GitHub**](https://github.com/sponsors/crazy-max)
or by making a [PayPal donation](https://www.paypal.me/crazyws) to ensure this
journey continues indefinitely!

Thanks again for your support, it is much appreciated! :pray:

## License

MIT. See `LICENSE` for more details.
