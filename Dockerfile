FROM debian:latest

ENV DEBIAN_FRONTEND noninteractive

RUN apt-get update

RUN apt-get -y --no-install-recommends --allow-unauthenticated install \
   build-essential \
   python3 \
   git \
   zip \
   unzip \
   xz-utils \
   wget \
   curl \
   ca-certificates \
   make \
   bash \
   bc \
   cmake \
   bzip2 \
   autoconf \
   libtool \
   automake \
   bison


WORKDIR /opt


RUN git clone --depth 1 git://git.code.sf.net/p/ngspice/ngspice && \
    cd ngspice && \
    BUILD="build-wasm" && \
    mkdir -p "$BUILD" && \
    ./autogen.sh && \
    cd "$BUILD" && \
    emconfigure ../configure --host=wasm32-unknown-emscripten \
    --enable-static \
    --disable-shared \
    --with-ngshared \
    --disable-debug \
    --disable-openmp \
    --without-x \
    --with-readline=no \
    --disable-xspice \
    --disable-cider \
    --enable-osdi=no \
    --enable-pss \
    CFLAGS="-O2" && \
    emmake make -j"$(nproc)" STATIC= libngspice_la_CFLAGS= libngspice_la_LDFLAGS=-static

    make -j`nproc` && \
    make install && \
    cd .. && \
    ls -R


# 3. static libngspice for wasm32. --with-ngshared makes configure add
# -shared to every sub-library (STATIC), which libtool cannot do for
# Emscripten; build everything static instead.


(cd "$BUILD" &&  > configure.log 2>&1) ||
  { tail -20 "$BUILD/configure.log" >&2; exit 1; }
(cd "$BUILD" > make.log 2>&1) ||
  { grep -E "error" "$BUILD/make.log" | head -20 >&2; exit 1; }

RUN git clone --depth 1 https://github.com/emscripten-core/emsdk.git
RUN cd emsdk && ./emsdk install latest && ./emsdk activate latest