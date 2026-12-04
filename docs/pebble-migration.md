# Pebble process management and migration

This guide covers the `workbench` image. It moved here from [`workbench/README.md`](../workbench/README.md) to keep that README under Docker Hub's size limit.

> [!NOTE]
> Pebble replaces supervisord in releases **after** 2026.11. Currently published images (including 2026.11.x) still use supervisord, `/startup/*` `.conf` files, and `/etc/supervisor/supervisord.conf`; the Pebble behavior below applies only to later releases.

Workbench runs several services inside the container under [Pebble](https://github.com/canonical/pebble), which runs as PID 1. Pebble starts the services, forwards `SIGTERM` to them, and reaps orphaned processes, so `docker run --init` is not needed. Every service is configured to shut the container down when it exits (`on-success: shutdown`, `on-failure: shutdown`), so the container fails fast on startup errors.

> [!NOTE]
> Running multiple services in a single container is generally an anti-pattern. The image uses this approach as a workaround until Workbench can handle users and supporting processes in a more container-friendly way.

Pebble reads service definitions from layer files in `/var/lib/posit-pebble/layers/` (`$PEBBLE/layers/`) and merges them in filename order. The image manages these services:

- **Workbench** (`rstudio-workbench`): the main server process, defined in `001-product.yaml`. Pebble waits up to 110 seconds after `SIGTERM` for the server to stop and the license to deactivate before sending `SIGKILL`.
- **Job Launcher** (`rstudio-launcher`): enables Positron, RStudio, JupyterLab, and VS Code sessions, as well as integration with job schedulers like Slurm and Kubernetes. Enabled by default and defined in the same layer file. To disable, set `PWB_LAUNCHER=false` and override the service in a custom layer (see below).
- **sssd** (Standard only): provides user provisioning when connected to an LDAP directory or other user store. Enabled by default with a placeholder domain that does nothing. To use your own directory, mount required `.conf` files into `/etc/sssd/conf.d/` (see [User provisioning](../workbench/README.md#user-provisioning)). To disable entirely, set `PWB_SSSD=false`. The entrypoint adds the sssd layer (`002-sssd.yaml`) only when the container runs as `root` and `PWB_SSSD` is `true`.

To inspect the running services:

```bash
docker exec <container> pebble services
```

## Custom services

To run additional services inside the container, or to change a built-in service, mount a Pebble layer file into `/var/lib/posit-pebble/layers/` as an individual file. Do not mount over the whole directory, which would remove the built-in layers. Pebble merges layers in filename order, and a later layer may modify `rstudio-workbench` or `rstudio-launcher` with `override: merge` or `override: replace`. In Kubernetes, `initContainers` or sidecar containers are often a better fit.

```yaml
# 110-custom.yaml
services:
  my-exporter:
    override: replace
    # `sh -c 'exec ...'` makes an unstartable command exit and trigger `on-failure`
    command: /bin/sh -c 'exec /usr/local/bin/my-exporter --port 9100'
    startup: enabled
    # Pebble restarts on exit by default; use `ignore`, or `shutdown` to stop the container
    on-success: ignore
    on-failure: ignore
```

```bash
docker run -d \
  -v "$PWD/110-custom.yaml:/var/lib/posit-pebble/layers/110-custom.yaml:ro" \
  ghcr.io/posit-dev/workbench:latest
```

See the [Pebble layer specification](https://documentation.ubuntu.com/pebble/reference/layer-specification/) for all options.

## Entrypoint and command overrides

The image runs Pebble as PID 1. The Standard variant uses `/usr/local/bin/entrypoint.sh`, which stages the sssd layer and then runs `exec pebble run --verbose`. The Minimal variant uses `ENTRYPOINT ["pebble", "run", "--verbose"]` directly.

Arguments passed after the image name are arguments to `pebble run`, not a replacement command. To run a different command, override the entrypoint:

```bash
docker run --rm -it --entrypoint /bin/bash ghcr.io/posit-dev/workbench -c 'cat /etc/os-release'
```

In Kubernetes, set `command` (not only `args`) to replace the entrypoint.

## Migrating from supervisord

Earlier images ran `supervisord` and read `.conf` files from `/startup/{base,launcher,user-provisioning,custom}`. Those directories and `/etc/supervisor/supervisord.conf` no longer exist, and supervisord `.conf` files mounted there are ignored. Convert each `[program:x]` section to a Pebble layer file under `/var/lib/posit-pebble/layers/` (named `NNN-label.yaml` with `NNN` from `110` to `999`; `100`-`109` are reserved for the Helm chart).

```ini
; /startup/custom/my-exporter.conf
[program:my-exporter]
command=/usr/local/bin/my-exporter --port 9100
autorestart=false
stdout_logfile=/dev/stdout
stdout_logfile_maxbytes=0
```

becomes

```yaml
# /var/lib/posit-pebble/layers/110-my-exporter.yaml
services:
  my-exporter:
    override: replace
    command: /bin/sh -c 'exec /usr/local/bin/my-exporter --port 9100'
    startup: enabled
    on-success: shutdown
    on-failure: shutdown
```

Pebble sends service output to stdout and stderr, so no log settings are needed. The `sh -c 'exec ...'` wrapper is needed because Pebble does not run `on-failure` when it cannot start a command (such as a missing binary). `autorestart=false` corresponds to Pebble's `on-success: ignore` and `on-failure: ignore`; Pebble's default is to restart on both success and failure. The example above keeps `shutdown` for both actions, which reproduces the old eventlistener that stopped the container whenever any program exited. Use `ignore` if the service may exit without restarting or stopping the container. To disable the Job Launcher, which was done by mounting an empty volume over `/startup/launcher`, set `PWB_LAUNCHER=false` and disable the service with a layer such as:

```yaml
# 110-no-launcher.yaml
services:
  rstudio-launcher:
    override: merge
    startup: disabled
    on-success: ignore
    on-failure: ignore
```
