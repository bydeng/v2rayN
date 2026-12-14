#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 4 ]]; then
  echo "usage: $0 <arm64|x64> <publish-dir> <core-archive-url> <output-zip>" >&2
  exit 2
fi

arch="$1"
publish_dir="$2"
core_url="$3"
output_zip="$4"
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

package_name="v2rayN-macos-${arch}"
package_dir="$work_dir/$package_name"
core_dir="$work_dir/core"

mkdir -p "$package_dir" "$core_dir"
cp -a "$publish_dir/." "$package_dir/"

curl --fail --location --retry 3 "$core_url" --output "$work_dir/core.zip"
unzip -q "$work_dir/core.zip" -d "$core_dir"

core_root="$(find "$core_dir" -mindepth 1 -maxdepth 1 -type d -name 'v2rayN-macos-*' -print -quit)"
if [[ -z "$core_root" || ! -d "$core_root/bin" ]]; then
  echo "core archive does not contain the expected bin directory" >&2
  exit 1
fi

mkdir -p "$package_dir/bin"
cp -a "$core_root/bin/sing_box" "$package_dir/bin/"
cp -a "$core_root/bin/xray" "$package_dir/bin/"
cp -a "$core_root/bin/srss" "$package_dir/bin/"

for file in geosite.dat geoip.dat Country.mmdb geoip.metadb geoip-only-cn-private.dat; do
  if [[ -f "$core_root/bin/$file" ]]; then
    cp -a "$core_root/bin/$file" "$package_dir/bin/"
  fi
done

chmod +x "$package_dir/v2rayN" "$package_dir/AmazTool" \
  "$package_dir/bin/sing_box/sing-box" "$package_dir/bin/xray/xray"

(
  cd "$work_dir"
  zip -qry "$output_zip" "$package_name"
)
