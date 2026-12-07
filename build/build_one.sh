#!/bin/bash
# Manual replacement for build.sh (its getopt usage is incompatible with macOS
# BSD getopt). Builds one platform/arch context and extracts the binary.
set -eu
P="$1"            # e.g. ubuntu20
ARCH="${2:-x86_64}"
SCRIPTPATH="$(cd "$(dirname "$0")" && pwd -P)"
CTX="${SCRIPTPATH}/${P}/${ARCH}"
OUT="${SCRIPTPATH}/../binaries/${P}/${ARCH}"

cd "${CTX}"
# clean previous context copies (keep Dockerfile)
rm -rf libsupp include traceroute openssl placeholder_openssl default.rules Makefile VERSION compile.sh
cp -r "${SCRIPTPATH}"/../libsupp "${SCRIPTPATH}"/../include "${SCRIPTPATH}"/../traceroute ./
cp "${SCRIPTPATH}"/../Makefile "${SCRIPTPATH}"/../VERSION "${SCRIPTPATH}"/../default.rules ./
cp "${SCRIPTPATH}"/compile.sh ./

echo "==> docker build ${P}/${ARCH} (linux/amd64)"
DOCKER_DEFAULT_PLATFORM=linux/amd64 docker build -t "traceroute:${P}-${ARCH}" .

CID="traceroute_${P}_${ARCH}_container"
docker container rm -f "${CID}" >/dev/null 2>&1 || true
docker create --name "${CID}" "traceroute:${P}-${ARCH}" >/dev/null
mkdir -p "${OUT}"
# back up any pre-existing repo binary once
if [ -f "${OUT}/traceroute" ] && [ ! -f "${OUT}/traceroute.prebuilt" ]; then
    cp "${OUT}/traceroute" "${OUT}/traceroute.prebuilt"
fi
docker cp "${CID}":/traceroute/traceroute/traceroute "${OUT}/"
docker container rm "${CID}" >/dev/null
# clean context copies again (same as build.sh clean_folder)
rm -rf libsupp include traceroute openssl placeholder_openssl default.rules Makefile VERSION compile.sh
echo "==> done: ${OUT}/traceroute"