<a href="https://posit.co/products/enterprise/workbench">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://cdn.posit.co/platform/containers/logos/logo_workbenchtag-reverse.svg">
  <source media="(prefers-color-scheme: light)" srcset="https://cdn.posit.co/platform/containers/logos/logo_workbenchtag-fullcolor.svg">
  <img alt="Posit Workbench Logo" src="https://cdn.posit.co/platform/containers/logos/logo_workbenchtag-fullcolor.svg">
</picture>
</a>

# Posit Workbench Session container image

These container images provide the session runtime environments for [Workbench](https://docs.posit.co/ide/server-pro/) in Kubernetes. Each image bundles a specific R and Python version pair, along with Jupyter, Quarto, and Posit Professional Drivers, so that user sessions run in an environment matching the user's language requirements.

[![GitHub Repository](https://img.shields.io/badge/github-repo?logo=github&color=grey)](https://github.com/posit-dev/images-workbench)
[![GitHub Workflow Status](https://img.shields.io/github/actions/workflow/status/posit-dev/images-workbench/session.yml?branch=main)](https://github.com/posit-dev/images-workbench/actions/workflows/session.yml)
[![Latest Version](https://img.shields.io/docker/v/posit/workbench-session/latest?sort=semver&label=latest)](https://hub.docker.com/r/posit/workbench-session/tags)
![Docker Hub Pulls](https://img.shields.io/docker/pulls/posit/workbench-session)
![Docker Image Size](https://img.shields.io/docker/image-size/posit/workbench-session/latest)

> [!TIP]
> Deploying on Kubernetes? Try the <a href="https://docs.posit.co/helm/charts/rstudio-workbench/README.html">Posit Workbench Helm chart</a>!

## Quick reference

|                           |                                                                                                                                                                                                                                                                                                            |
|---------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **Maintained by**         | [the Posit Docker team](https://github.com/posit-dev/images)                                                                                                                                                                                                                                               |
| **Where to get help**     | [GitHub Issues](https://github.com/posit-dev/images-workbench/issues), [Images Discussion Board](https://github.com/posit-dev/images/discussions), [the Posit Community Forum](https://forum.posit.co/c/posit-professional-hosted), [Posit Support](https://support.posit.co/hc/en-us)  |
| **Where to file issues**  | [https://github.com/posit-dev/images-workbench/issues](https://github.com/posit-dev/images-workbench/issues)                                                                                                                                                                                               |
| **Source**                | [https://github.com/posit-dev/images-workbench](https://github.com/posit-dev/images-workbench)                                                                                                                                                                                                             |
| **License**               | [MIT](https://github.com/posit-dev/images-workbench/blob/main/LICENSE.md)                                                                                                                                                                                                                                  |
| **Product documentation** | [Posit Workbench documentation](https://docs.posit.co/ide/server-pro/), [Job Launcher overview](https://docs.posit.co/ide/server-pro/admin/job_launcher/job_launcher.html), [Kubernetes integration guide](https://docs.posit.co/ide/server-pro/integration/kubernetes.html)                               |

## Related images

For Kubernetes deployments, Workbench uses several images together. See the [repository README](https://github.com/posit-dev/images-workbench#deploying-on-kubernetes) for Helm configuration.

| Image | Description | Docker Hub | GHCR |
|:------|:------------|:-----------|:-----|
| `workbench` | The Posit Workbench server | [posit/workbench](https://hub.docker.com/r/posit/workbench) | [posit-dev/workbench](https://github.com/posit-dev/images-workbench/pkgs/container/workbench) |
| `workbench-session-init` | Init container providing session runtime components | [posit/workbench-session-init](https://hub.docker.com/r/posit/workbench-session-init) | [posit-dev/workbench-session-init](https://github.com/posit-dev/images-workbench/pkgs/container/workbench-session-init) |
| `workbench-positron-init` | Init container providing Positron IDE components | [posit/workbench-positron-init](https://hub.docker.com/r/posit/workbench-positron-init) | [posit-dev/workbench-positron-init](https://github.com/posit-dev/images-workbench/pkgs/container/workbench-positron-init) |

## How to use this image

Do not run these images directly. The Workbench Job Launcher schedules them as session pods when users start sessions on Kubernetes. Each pod runs an interactive session (RStudio Pro, VS Code, Positron, or Jupyter) using the R and Python versions baked into the image. You should pick the image(s) with the R and Python versions that best match your needs, extend the image with additional libraries and packages you require, or build your own from scratch. The `workbench-session-init` and `workbench-positron-init` init containers supply the session runtime components that the session image itself does not bundle.

Configure these images as session images for Workbench through any of the following methods:

1. **Helm chart values:** The `rstudio/rstudio-workbench` Helm chart includes a default set of session images. See the [repository README](https://github.com/posit-dev/images-workbench#deploying-on-kubernetes) for configuration details.
2. **Launcher configuration:** Define available session images in the Workbench Job Launcher configuration. See [Using Docker images with Posit Workbench, Launcher, and Kubernetes](https://support.posit.co/hc/en-us/articles/360019253393-Using-Docker-images-with-Posit-Workbench-Launcher-and-Kubernetes).

## Image tags

Posit publishes images to:
- Docker Hub: `docker.io/posit/workbench-session`
- GitHub Container Registry: `ghcr.io/posit-dev/workbench-session`

Ubuntu 24.04 is the default OS. The Standard (`std`) variant is the default; tags without a variant suffix resolve to it.

The tag format is: `R{r_version}-python{python_version}-{os}[-{variant}]`

Examples:
- `R4.5.2-python3.14.3-ubuntu-24.04` — R 4.5.2, Python 3.14.3, Ubuntu 24.04, standard variant
- `R4.5.2-python3.14.3-ubuntu-24.04-std` — Explicit standard variant
- `R4.5.2-python3.14.3-ubuntu-24.04-min` — Minimal variant
- `R4.6.2-python3.15.2-ubuntu-26.04` — R 4.6.2, Python 3.15.2, Ubuntu 26.04, standard variant
- `R4.3.3-python3.11.15-ubuntu-24.04` — R 4.3.3, Python 3.11.15, Ubuntu 24.04, standard variant

## Supported versions

Posit builds `workbench-session` as a matrix. Each tag is one combination of:

- **R and Python:** the two newest minor versions of each, with the newest patch release of each minor. R and Python are crossed, so there are up to four R and Python combinations per variant and OS.
- **Quarto:** the latest version, included in every image.
- **Variants:** Standard (`std`) and Minimal (`min`).
- **Operating systems:** Ubuntu 26.04 and Ubuntu 24.04 (the default), each for `linux/amd64` and `linux/arm64`.

The [`session.yml`](https://github.com/posit-dev/images-workbench/blob/main/.github/workflows/session.yml) workflow rebuilds the matrix weekly and on merges to `main`. Versions are resolved at build time, so older R and Python minors age out of the matrix as new ones are released. Existing tags stay available, but receive no further rebuilds. If you need a version for longer, pin a tag you control, or extend or mirror an image into your own registry.

## Architectures

Posit publishes Ubuntu 24.04 and Ubuntu 26.04 session images for both `linux/amd64` and `linux/arm64`. Pull the same tag from either platform. Docker selects the matching manifest automatically. Posit no longer publishes new Ubuntu 22.04 session images; existing Ubuntu 22.04 tags remain available.

> [!WARNING]
> Posit builds these images for both `linux/amd64` and `linux/arm64`, but builds the `workbench` and `workbench-session-init` images for `linux/amd64` only. `linux/arm64` builds for those images remain in developer preview until ARM64 platform support is officially added for Workbench.

## Installed software

Each image includes:

| Component                  | Path                                |
|----------------------------|-------------------------------------|
| R                          | `/opt/R/{version}/bin/R`            |
| Python                     | `/opt/python/{version}/bin/python3` |
| JupyterLab                 | Installed under the bundled Python  |
| Quarto                     | `/opt/quarto/bin/quarto`            |
| TinyTeX                    | `/opt/TinyTeX/bin/`                 |
| Posit Professional Drivers | `/opt/rstudio-drivers/`             |

`/opt/R/default` and `/opt/python/default` link to the image's R and Python versions. `R`, `Rscript`, `python`, `python3`, `pip`, and `pip3` are linked into `/usr/local/bin` through them, so they are on the default `PATH` ahead of any system `/usr/bin/python3`. The bundled Python is marked externally managed, so use a virtual environment to install Python packages with `pip`.

These images do not bundle the Workbench session components themselves. The `workbench-session-init` init container provides those components at runtime through a shared volume.

## Image variants

Two variants are available:

| Variant | Description |
|---|---|
| Standard (`std`) | Opinionated image, runs out of the box. Bundles R, Python, Jupyter, Quarto, TinyTeX, and Posit Professional Drivers, plus a curated set of system development libraries that cover the most commonly used CRAN and PyPI packages. |
| Minimal (`min`) | Same runtime stack as Standard (R, Python, Jupyter, Quarto, TinyTeX, Posit Professional Drivers) without the additional system development libraries. Use this variant as a starting point for custom images when you want to control which system libraries are present. |

Both variants ship the same R, Python, Jupyter, Quarto, TinyTeX, and Posit Professional Drivers versions for a given tag. The Containerfiles in this repository under `workbench-session/matrix/` document the exact packages installed in any tag.

See [extending examples](https://github.com/posit-dev/images-examples/tree/main/extending) for how to build on the Minimal image.

## User

These images do not declare a `USER`. Containers start as `root`. The Workbench Job Launcher manages the runtime user when scheduling session pods, dropping privileges to the signed-in user as configured by the Workbench administrator.

## Examples

### Extending an image with additional R packages

Use any tag as a base for a derived image with additional dependencies. For example, an image with Tidyverse pre-installed:

```dockerfile
FROM ghcr.io/posit-dev/workbench-session:R4.5.2-python3.14.3-ubuntu-24.04

RUN /opt/R/4.5.2/bin/R -e 'install.packages("tidyverse", repos = "https://p3m.dev/cran/__linux__/noble/latest")'
```

See [session extending examples](https://github.com/posit-dev/images-examples/tree/main/extending/workbench/session) for additional patterns, including pre-installing Python packages and system dependencies.

## Migrating from legacy image

These images replace the legacy [`rstudio/workbench-session`](https://hub.docker.com/r/rstudio/workbench-session) and [`rstudio/r-session-complete`](https://hub.docker.com/r/rstudio/r-session-complete) images. The runtime tools are unchanged. R, Python, Jupyter, Quarto, and Posit Professional Drivers install at the same paths under `/opt`, and Workbench schedules sessions into these images the same way. The differences are in how Posit publishes, tags, and packages the images and their session components.

### Image references

Posit published the legacy images as `rstudio/workbench-session` and `rstudio/r-session-complete` on Docker Hub and at the equivalent paths on GitHub Container Registry, with tags like `ubuntu2204-r{R1}_{R2}-py{Py1}_{Py2}` for `linux/amd64` only. Update your image references to one of the replacement locations and pick a tag that pins to your desired R, Python, and OS versions. See [Image tags](#image-tags) and [Architectures](#architectures).

### Tag format

Legacy `workbench-session` tags bundled two R versions and two Python versions per image, for example `ubuntu2204-r4.4.1_4.3.3-py3.12.6_3.11.10`. Replacement tags pin a single R and Python version per image and follow `R{r_version}-python{python_version}-{os}`, for example `R4.5.2-python3.14.3-ubuntu-24.04`. To cover the same set of R and Python combinations, configure Workbench to use multiple session images instead of one.

### Quarto installation path

The legacy images installed Quarto under `/opt/quarto/{version}/bin/quarto`. The new `workbench-session` images install Quarto under `/opt/quarto/bin/quarto` from the Posit Apt repository. `quarto` and its installed tools are still symlinked to the system `PATH`. Update any references to the Quarto path accordingly.

### Session components

The legacy `r-session-complete` image bundled the Workbench session components directly. The `workbench-session` image does not. Instead, the `workbench-session-init` init container delivers session components into the session pod through a shared volume at runtime.

`r-session-complete` will not be supported by this repository. If you are still using `r-session-complete`, migrate to the new `workbench-session` images and enable the `workbench-session-init` init container. See the [`workbench-session-init` README](https://github.com/posit-dev/images-workbench/blob/main/workbench-session-init/README.md) for additional details.

The legacy `rstudio/workbench-session` image already followed this init container pattern, so this migration step does not apply when moving from `rstudio/workbench-session`.

### What did not change

- R, Python, Jupyter, and Posit Professional Drivers installation paths under `/opt`
- `/opt/R/default` and `/opt/python/default`, and `R`, `Rscript`, `python`, `python3`, `pip`, and `pip3` on `PATH` through `/usr/local/bin`
- The role of these images as session execution environments managed by the Workbench Job Launcher
- The system dependencies bundled to support popular R packages

## Caveats

### Security

Review these images before using them in production. Organizations with specific Common Vulnerabilities and Exposures (CVE) or vulnerability requirements can rebuild these images to meet their security standards.

Posit rebuilds published images weekly for Posit product editions under active support to pull in operating system patches.

### Image dependency licenses

These images contain third-party software (R, Python, Jupyter, Quarto, TinyTeX, Posit Professional Drivers, system libraries, and their transitive dependencies) under various licenses. You are responsible for confirming that these images and their dependencies comply with all applicable licenses.
