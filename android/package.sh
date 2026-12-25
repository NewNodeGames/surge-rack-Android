#!/usr/bin/env bash
# Turn a built libplugin_surgextrack.so into a RackDroid .rdmod: a plain zip with
# plugin.json, one libplugin_*.so, the resources and thumbs/<module slug>.webp.
# Usage: TOOLCHAIN=<ndk llvm bin dir> android/package.sh <library> <output dir>
set -euo pipefail

library=$(realpath "$1")
mkdir -p "$2"
out=$(realpath "$2")
cd "$(dirname "$0")/.."

slug=$(jq -r .slug plugin.json)
version=$(jq -r .version plugin.json)
name="libplugin_${slug,,}.so"
stage="$out/$slug"
data="$stage/build/surge-data"

rm -rf "$stage"
mkdir -p "$data" "$stage/thumbs"
cp plugin.json LICENSE README.md "$stage/"
cp -R res "$stage/"
# Same data as "make dist"
cp surge/resources/surge-shared/{windows.wt,configuration.xml} "$data/"
cp -R surge/resources/data/{wavetables,fx_presets} "$data/"
cp -R res/surge_extra_data/fx_presets "$data/"
"$TOOLCHAIN/llvm-strip" -o "$stage/$name" "$library"

# Fail here rather than on the device if RackDroid could not load it
"$TOOLCHAIN/llvm-readelf" -hdW "$stage/$name" > "$out/elf.txt"
for expected in AArch64 "soname: \[$name\]" '\[librack_engine.so\]' '\[libc++_shared.so\]'; do
  grep -q -- "$expected" "$out/elf.txt" || { echo "::error::$name: missing $expected"; exit 1; }
done

# RackDroid's module browser draws nothing itself: no file, empty tile
for module in $(jq -r '.modules[].slug' plugin.json); do
  cp "android/thumbs/$module.webp" "$stage/thumbs/" \
    || echo "::warning::$module has no thumbnail in android/thumbs"
done

package="$out/$slug-$version-android-arm64.rdmod"
rm -f "$package"
(cd "$stage" && zip -qr "$package" .)
echo "$package"
