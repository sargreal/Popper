FROM swipl:9.2.9

ARG VERSION=main

# Use a dedicated virtual environment to avoid Debian's externally-managed-environment restriction (PEP 668) 
# and keep the system Python clean. Only install minimal build deps, then purge them.
ENV VENV_PATH=/opt/poppervenv
ENV PATH="${VENV_PATH}/bin:${PATH}"

RUN set -eux; \
    apt-get update; \
    # Install runtime basics plus temporary build deps (gcc, g++, make, headers) for janus_swi compilation
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        python3-venv git ca-certificates \
        build-essential python3-dev; \
    python3 -m venv "${VENV_PATH}"; \
    # Upgrade pip inside venv (safe, not system-wide) and install Popper (which pulls janus_swi)
    "${VENV_PATH}/bin/pip" install --no-cache-dir --upgrade pip; \
    "${VENV_PATH}/bin/pip" install --no-cache-dir git+https://github.com/logic-and-learning-lab/Popper@${VERSION}; \
    # Remove build-only packages and clean apt & pip caches to slim image
    apt-get purge -y --auto-remove git build-essential python3-dev python3-venv; \
    rm -rf /var/lib/apt/lists/* /root/.cache

WORKDIR /app

ENTRYPOINT [ "popper-ilp" ]