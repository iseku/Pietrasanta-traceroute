FROM ubuntu:22.04
# QUIC disabled per user request (feature unused). Building with DISABLE_OPENSSL=1
# removes the OpenSSL dependency entirely -> binary only needs glibc, more portable.
RUN apt-get update && apt-get install -y --no-install-recommends make gcc libc6-dev
RUN mkdir traceroute
COPY libsupp/ /traceroute/libsupp/
COPY include/ /traceroute/include/
COPY traceroute/ /traceroute/traceroute/
COPY Makefile VERSION /traceroute/
WORKDIR /traceroute
RUN make traceroute DISABLE_OPENSSL=1