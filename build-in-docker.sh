#!/bin/bash

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin" # linux, double confirmed

echo "User: $(whoami) UID: $(id -u) GID: $(id -g)"

OS=$(uname -s)
ARCH=$(uname -m)
KERNEL=$(uname -r)
    
echo "OS: $OS | Architecture: $ARCH | Kernel: $KERNEL"

if [[ "$ARCH" == "aarch64" || "$ARCH" == "arm64" ]]; then
    echo "Running on 64-bit ARM"
fi
    
# cp /opt/ngspice/dist/* /dist
mkdir -p /dist && cp -r /opt/ngspice/dist/* /dist/
