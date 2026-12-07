FROM ubuntu:20.04
# Ubuntu 20.04 ships OpenSSL 1.1.1 only; QUIC support requires OpenSSL 3.x.
# Per user decision, build WITHOUT QUIC (DISABLE_OPENSSL=1) so the binary
# runs on stock Ubuntu 20.04 with no OpenSSL dependency.
RUN apt-get update && apt-get install -y --no-install-recommends make gcc libc6-dev
RUN mkdir traceroute
COPY libsupp/ /traceroute/libsupp/
COPY include/ /traceroute/include/
COPY traceroute/ /traceroute/traceroute/
COPY Makefile VERSION /traceroute/
WORKDIR /traceroute
RUN make traceroute DISABLE_OPENSSL=1