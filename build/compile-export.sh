#!/bin/sh
# Normal offline build: export before removing the temporary container.
set -eu
HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
image=$1
target=$2
subtarget=$3
output=$4
mkdir -p "$output"
output=$(CDPATH= cd -- "$output" && pwd)
if [ -e "$output/targets" ] || [ -e "$output/packages" ]; then
  echo "Output already contains artifacts: $output; choose a new OUTPUT_DIR" >&2
  exit 2
fi
container=$(docker create --user root --network none --mount "type=bind,src=$HERE/compile-container.sh,dst=/compile.sh,readonly" "$image" bash /compile.sh "$target" "$subtarget")
echo "Temporary compile container: $container"
if ! docker start -a "$container"; then
  echo "Build failed; retained container $container for recovery" >&2
  exit 1
fi
code=$(docker inspect --format '{{.State.ExitCode}}' "$container")
if [ "$code" != 0 ]; then
  echo "Build failed ($code); retained container $container" >&2
  exit 1
fi
docker cp "$container:/out/." "$output/"
docker run --rm --network none --mount "type=bind,src=$output,dst=/export,readonly" --entrypoint bash "$image" -c 'cd /export && sha256sum -c checksums.sha256'
docker rm "$container"
echo "Export verified; compile container removed. Artifacts: $output"
