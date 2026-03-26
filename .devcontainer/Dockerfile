FROM mcr.microsoft.com/devcontainers/cpp:1-ubuntu-22.04
# FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    libboost-all-dev \
    libeigen3-dev \
    python3 \
    python3-pip \
    curl wget unzip \
    libtinyxml2-dev \
    lcov \
    libgdal-dev \
    ca-certificates \
    doxygen \
    g++ \
    libpython3-dev \
    python3-matplotlib \
    python3-tk \
    libgtest-dev \
    libtbb-dev \
    swig \
    libgeos-dev \
    gnuplot \
    nlohmann-json3-dev \
    libyaml-cpp-dev \
    nodejs \
    npm \
    && rm -rf /var/lib/apt/lists/*

# (Optional) Install Catch2 or GoogleTest
RUN pip3 install conan shapely plotly # if you want Conan for dependency management

# Install Fields2Cover
RUN pip3 install gcovr \
    && git clone https://github.com/Fields2Cover/Fields2Cover.git /Fields2Cover \
    && cd /Fields2Cover \
    && mkdir build \
    && cd build \
    && cmake \
    -DCMAKE_BUILD_TYPE=Release -DUSE_ORTOOLS_RELEASE=ON .. \
    -DCMAKE_CXX_STANDARD=17 \
    -DCMAKE_CXX_STANDARD_REQUIRED=ON \
    -DCMAKE_EXE_LINKER_FLAGS="-lstdc++fs" \
    && make \
    && make install

RUN mkdir -p /Nodejs \
    && cd /Nodejs \
    && npm install -g node-gyp && npm install node-addon-api node
    
# Devlopment only
RUN apt-get remove -y nodejs npm libnode-dev \
    && apt-get autoremove -y \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && curl -fsSL https://deb.nodesource.com/setup_18.x | bash - \
    && apt-get install -y nodejs 

# Avoid BuildKit undefined variable error when LD_LIBRARY_PATH is not already set
ARG LD_LIBRARY_PATH
ENV LD_LIBRARY_PATH="/usr/local/lib:${LD_LIBRARY_PATH}"

# [Optional] Uncomment this section to install additional vcpkg ports.
# RUN su vscode -c "${VCPKG_ROOT}/vcpkg install <your-port-name-here>"

# [Optional] Uncomment this section to install additional packages.
# RUN apt-get update && export DEBIAN_FRONTEND=noninteractive \
#     && apt-get -y install --no-install-recommends <your-package-list-here>
