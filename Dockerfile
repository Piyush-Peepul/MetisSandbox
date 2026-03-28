# ─── Stage 1: Build Fields2Cover ──────────────────────────────────────────────
# The pre-compiled metis_map_editor.node was built against Fields2Cover on
# Ubuntu 22.04. We reproduce the same environment so all shared libraries match.
FROM ubuntu:22.04 AS f2c-builder

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    libboost-all-dev \
    libeigen3-dev \
    python3 \
    python3-pip \
    libtinyxml2-dev \
    libgdal-dev \
    libgtest-dev \
    libtbb-dev \
    libgeos-dev \
    nlohmann-json3-dev \
    libyaml-cpp-dev \
    swig \
    && rm -rf /var/lib/apt/lists/*

RUN pip3 install gcovr

# Build Fields2Cover (same flags as devcontainer)
# After install, collect all bundled .so files (OR-Tools, steering_functions, etc.)
# into /usr/local/lib so they can be copied cleanly to the runtime stage.
RUN git clone https://github.com/Fields2Cover/Fields2Cover.git /Fields2Cover \
    && cd /Fields2Cover \
    && mkdir build \
    && cd build \
    && cmake \
        -DCMAKE_BUILD_TYPE=Release \
        -DUSE_ORTOOLS_RELEASE=ON \
        -DCMAKE_CXX_STANDARD=17 \
        -DCMAKE_CXX_STANDARD_REQUIRED=ON \
        -DCMAKE_EXE_LINKER_FLAGS="-lstdc++fs" \
        .. \
    && make -j$(nproc) \
    && make install \
    && find /Fields2Cover/build/_deps -name "*.so*" -exec cp -P {} /usr/local/lib/ \; \
    && ldconfig

# ─── Stage 2: Runtime image ───────────────────────────────────────────────────
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Runtime shared libraries that metis_map_editor.node links against
RUN apt-get update && apt-get install -y \
    libboost-filesystem1.74.0 \
    libboost-system1.74.0 \
    libboost-thread1.74.0 \
    libboost-program-options1.74.0 \
    libtinyxml2-9 \
    libgdal30 \
    libtbb2 \
    libgeos3.10.2 \
    libgeos-c1v5 \
    libyaml-cpp0.7 \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Copy all libs installed by Fields2Cover (including bundled deps)
COPY --from=f2c-builder /usr/local/lib/ /usr/local/lib/
RUN ldconfig

# Install Node.js 18 (matches devcontainer)
RUN curl -fsSL https://deb.nodesource.com/setup_18.x | bash - \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy package files and install JS deps
COPY package.json ./
RUN npm install --omit=dev

# Copy the rest of the application
COPY server.js ./
COPY bindings/ ./bindings/
COPY examples/ ./examples/

ENV LD_LIBRARY_PATH="/usr/local/lib:${LD_LIBRARY_PATH}"
ENV NODE_ENV=production

EXPOSE 10000

CMD ["node", "server.js"]
