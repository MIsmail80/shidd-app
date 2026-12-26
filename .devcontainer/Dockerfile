# All development tools live in this image; nothing is installed on the host.
# To upgrade a tool, change its version (and checksum) here and rebuild.
FROM ubuntu:24.04

ARG FLUTTER_VERSION=3.50.4
ARG FLUTTER_SHA256=42e2c5ae1fb14b1653570b17d5f7b30d11cc3fb412d03e695ef8150bb8abf468
ARG CMDLINE_TOOLS=17093898
ARG CMDLINE_TOOLS_SHA1=004febf4fc1c08a429c3a8bb9811ce5b48c69652

ENV JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64 \
    ANDROID_HOME=/opt/android-sdk \
    LANG=C.UTF-8
ENV PATH=/opt/flutter/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl git openssh-client unzip xz-utils zip openjdk-21-jdk-headless sqlite3 libsqlite3-dev \
 && rm -rf /var/lib/apt/lists/*

# ubuntu:24.04 ships a default "ubuntu" user with uid 1000; replace it.
RUN userdel -r ubuntu 2>/dev/null || true; \
    useradd -m -u 1000 -s /bin/bash dev \
 && mkdir -p /opt/flutter /opt/android-sdk \
      /workspace/app/build /workspace/app/.dart_tool /workspace/app/android/.gradle \
      /home/dev/.gradle /home/dev/.pub-cache /home/dev/.android \
 && chown -R dev:dev /opt/flutter /opt/android-sdk /workspace /home/dev

USER dev

RUN curl -fsSL -o /tmp/tools.zip "https://dl.google.com/android/repository/commandlinetools-linux-${CMDLINE_TOOLS}_latest.zip" \
 && echo "${CMDLINE_TOOLS_SHA1}  /tmp/tools.zip" | sha1sum -c - \
 && mkdir -p $ANDROID_HOME/cmdline-tools \
 && unzip -q /tmp/tools.zip -d $ANDROID_HOME/cmdline-tools \
 && mv $ANDROID_HOME/cmdline-tools/cmdline-tools $ANDROID_HOME/cmdline-tools/latest \
 && rm /tmp/tools.zip \
 && (yes || true) | sdkmanager --licenses >/dev/null \
 && sdkmanager --install "platform-tools" "platforms;android-36" "build-tools;36.0.0" "ndk;28.2.13676358" >/dev/null

RUN curl -fsSL -o /tmp/flutter.tar.xz "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
 && echo "${FLUTTER_SHA256}  /tmp/flutter.tar.xz" | sha256sum -c - \
 && tar -xJf /tmp/flutter.tar.xz -C /opt \
 && rm /tmp/flutter.tar.xz \
 && flutter config --no-analytics \
 && flutter precache --android --web

# The project folder belongs to the host user, which Git rejects by default.
USER root
RUN git config --system --add safe.directory /workspace \
 && git config --system --add safe.directory /workspace/.git
USER dev

WORKDIR /workspace
CMD ["sleep", "infinity"]
