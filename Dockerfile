FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl unzip git apt-transport-https gnupg \
    && rm -rf /var/lib/apt/lists/*

# Install hyperfine
RUN curl -fsSL https://github.com/sharkdp/hyperfine/releases/download/v1.20.0/hyperfine_1.20.0_arm64.deb -o /tmp/hyperfine.deb \
    && dpkg -i /tmp/hyperfine.deb && rm /tmp/hyperfine.deb

# Dart versions to install
ENV DART_VERSIONS="3.0.7 3.1.5 3.2.6 3.3.4 3.4.4 3.5.4 3.6.2 3.7.3 3.8.3 3.9.4 3.10.9 3.11.2"

# Download and install all Dart SDKs side by side
RUN for ver in $DART_VERSIONS; do \
      echo "Installing Dart $ver..." && \
      curl -fsSL "https://storage.googleapis.com/dart-archive/channels/stable/release/$ver/sdk/dartsdk-linux-arm64-release.zip" \
        -o /tmp/dart-$ver.zip && \
      unzip -q /tmp/dart-$ver.zip -d /opt/dart-$ver && \
      rm /tmp/dart-$ver.zip; \
    done

COPY benchmark.dart /benchmark.dart

# AOT compile the benchmark with each version
RUN for ver in $DART_VERSIONS; do \
      echo "AOT compiling with Dart $ver..." && \
      /opt/dart-$ver/dart-sdk/bin/dart compile exe /benchmark.dart -o /benchmark-aot-$ver 2>&1 || \
      echo "AOT compile failed for $ver"; \
    done

# JIT snapshot compile the benchmark with each version
# jit-snapshot needs to run the program, so give it enough resources
RUN for ver in $DART_VERSIONS; do \
      echo "JIT snapshot compiling with Dart $ver..." && \
      /opt/dart-$ver/dart-sdk/bin/dart compile jit-snapshot \
        -o /benchmark-jit-$ver.jit /benchmark.dart 2>&1 && \
      echo "JIT snapshot OK for $ver" || \
      echo "JIT snapshot FAILED for $ver"; \
    done
RUN ls -la /benchmark-jit-*.jit 2>/dev/null || echo "WARNING: No JIT snapshots produced"

COPY run.sh /run.sh
RUN chmod +x /run.sh

ENTRYPOINT ["/run.sh"]
