FROM debian:latest

ENV DEBIAN_FRONTEND noninteractive

SHELL ["/bin/bash", "-c"]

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

RUN git clone --depth 1 https://github.com/emscripten-core/emsdk.git
RUN cd emsdk && ./emsdk install latest && ./emsdk activate latest

WORKDIR /opt

# 3. static libngspice for wasm32. --with-ngshared makes configure add
# -shared to every sub-library (STATIC), which libtool cannot do for
# Emscripten; build everything static instead.
RUN git clone --branch ngspice-47 --depth 1 git://git.code.sf.net/p/ngspice/ngspice && \
    cd ngspice && \
    BUILD="/opt/ngspice/build-wasm" && \
    mkdir -p "$BUILD" && \
    ./autogen.sh && \
    cd "$BUILD" && \
    source "/opt/emsdk/emsdk_env.sh" && \
    emcc --version && \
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
    CFLAGS="-O2 -Wno-error=implicit-function-declaration" && \
    emmake make -j"$(nproc)" STATIC= libngspice_la_CFLAGS= libngspice_la_LDFLAGS=-static && \
    OUT="/opt/ngspice/dist" && \
    mkdir -p "$OUT" && \
    EXPORTS=_ngSpice_Init,_ngSpice_Init_Sync,_ngSpice_Command,_ngSpice_Circ,_ngGet_Vec_Info,_ngSpice_CurPlot && \
    EXPORTS+=,_ngSpice_AllVecs,_ngSpice_AllPlots,_ngSpice_running,_ngSpice_SetBkpt,_malloc,_free && \
    em++ -O2 -fexceptions "$BUILD/src/.libs/libngspice.a" -o "$OUT/ngspice.mjs" \
       -sMODULARIZE=1 -sEXPORT_ES6=1 -sEXPORT_NAME=createNgspice \
       -sALLOW_MEMORY_GROWTH=1 -sALLOW_TABLE_GROWTH=1 -sENVIRONMENT=web,worker,node \
       -sEXIT_RUNTIME=0 -sEXPORTED_FUNCTIONS="$EXPORTS" \
       -sINCOMING_MODULE_JS_API=wasmBinary,locateFile,print,printErr \
       -sEXPORTED_RUNTIME_METHODS=FS,addFunction,UTF8ToString,stringToNewUTF8,HEAPF64,HEAPU32,HEAP32

# Print the UID and GID
CMD ./build-in-docker.sh



