FROM ubuntu:24.04@sha256:186072bba1b2f436cbb91ef2567abca677337cfc786c86e107d25b7072feef0c AS configuration-stage

ARG DEBIAN_FRONTEND=noninteractive

# Note that -euo pipefail restores sanity to bash scripts. Google it!
SHELL ["/bin/bash", "-euo", "pipefail", "-c"]
WORKDIR /buildroot


FROM configuration-stage AS code-checks-stage

ARG APT_INSTALL_CODE_CHECK_DEPS=building/install_scripts/apt_install_code_check_deps.sh
RUN --mount=type=bind,source=${APT_INSTALL_CODE_CHECK_DEPS},target=/temporary/${APT_INSTALL_CODE_CHECK_DEPS} \
    /temporary/${APT_INSTALL_CODE_CHECK_DEPS}

ARG CODE_CHECKS=building/scripts/code_checks.sh
RUN --mount=type=bind,source=building/,target=/temporary/building \
    --mount=type=bind,source=proto/,target=/temporary/proto \
    --mount=type=bind,source=sql/,target=/temporary/sql \
    /temporary/${CODE_CHECKS}


FROM configuration-stage AS version-check-stage

ARG APT_INSTALL_VERSION_CHECK_DEPS=building/install_scripts/apt_install_version_check_deps.sh
RUN --mount=type=bind,source=${APT_INSTALL_VERSION_CHECK_DEPS},target=/temporary/${APT_INSTALL_VERSION_CHECK_DEPS} \
    /temporary/${APT_INSTALL_VERSION_CHECK_DEPS}
COPY --from=bufbuild/buf:1.76.0@sha256:d81ef436d89faaffda2f5241ebccc9e4a5a9c3aed626a2dab1a54086b01487ed /usr/local/bin/buf /usr/local/bin/buf

# Mounts the whole repository because the check compares against the last release tag in .git.
ARG CHECK_VERSION=building/scripts/check_version.py
RUN --mount=type=bind,source=.,target=/temporary \
    cd /temporary; \
    python3 ${CHECK_VERSION}
