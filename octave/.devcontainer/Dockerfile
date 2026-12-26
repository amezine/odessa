FROM ubuntu:24.04

ARG OCTAVE_VERSION=8.4.0-1build5

ENV DEBIAN_FRONTEND=noninteractive

# Install only the headless Octave runtime at a locked version (with ODEPACK/lsode and SUNDIALS IDA)
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       "octave=${OCTAVE_VERSION}" \
       "octave-common=${OCTAVE_VERSION}" \
    && apt-mark hold octave octave-common \
    && rm -rf /var/lib/apt/lists/*

# Ensure the non-root user exists and set default workspace path (repo root mounted at /workspace)
RUN mkdir -p /workspace/octave && chown -R ubuntu:ubuntu /workspace

USER ubuntu
WORKDIR /workspace/octave

# Verify locked binary works cleanly and run the active-learning demo by default
CMD ["octave-cli", "--quiet", "--eval", "demo_dream7_active_learning"]
