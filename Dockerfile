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
    mkdir -p build && \
    ./autogen.sh && \
    cd build && \
    ../configure && \
    --prefix=../installation/ngspice \
    --with-ngshared \
    --enable-xspice && \
    make -j`nproc` && \
    make install && \
    cd .. && \
    ls -R

RUN git clone --depth 1 https://github.com/emscripten-core/emsdk.git
RUN cd emsdk && ./emsdk install latest && ./emsdk activate latest