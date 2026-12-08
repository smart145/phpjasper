#!/usr/bin/env bash
#
# Replace bin/<folder> with a JasperStarter release from
# https://github.com/smart145/jasperstarter/releases
#
# Usage: bin/update-jasperstarter.sh [VERSION] [FOLDER]
#   VERSION  release version without "v" (default: 3.7.0)
#   FOLDER   folder in bin/ to replace (default: jasperstarter)
#
# The jar files in <folder>/jdbc (JDBC drivers and font extensions) are kept.
# The release is downloaded with curl. If that fails (for example while the
# repository is private), the GitHub CLI (gh) is used with your login.
set -euo pipefail

repo="smart145/jasperstarter"
version="${1:-3.7.0}"
folder="${2:-jasperstarter}"
zip="jasperstarter-${version}-bin.zip"
bin_dir="$(cd "$(dirname "$0")" && pwd)"
target="${bin_dir}/${folder}"

# Work in bin/, so that the final moves are renames on the same file system.
tmp="$(mktemp -d "${bin_dir}/.update-jasperstarter.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT

echo "Downloading ${zip}"
if ! curl -fsSL --retry 3 -o "${tmp}/${zip}" \
    "https://github.com/${repo}/releases/download/v${version}/${zip}"; then
    if ! command -v gh >/dev/null 2>&1; then
        echo "error: download failed and gh is not installed" >&2
        exit 1
    fi
    echo "Download failed, trying the GitHub CLI"
    asset_id="$(gh api "repos/${repo}/releases/tags/v${version}" \
        --jq ".assets[] | select(.name == \"${zip}\") | .id")"
    if [ -z "$asset_id" ]; then
        echo "error: ${zip} not found in release v${version}" >&2
        exit 1
    fi
    gh api "repos/${repo}/releases/assets/${asset_id}" \
        -H "Accept: application/octet-stream" > "${tmp}/${zip}"
fi

unzip -q "${tmp}/${zip}" -d "$tmp"
new="${tmp}/jasperstarter"
if [ ! -f "${new}/bin/jasperstarter" ] || [ ! -f "${new}/lib/jasperstarter.jar" ]; then
    echo "error: unexpected layout in ${zip}" >&2
    exit 1
fi

# Keep the JDBC drivers and font extensions of the current installation.
if [ -d "${target}/jdbc" ]; then
    for jar in "${target}"/jdbc/*.jar; do
        [ -e "$jar" ] && cp -p "$jar" "${new}/jdbc/"
    done
fi

# Docs and examples are not used by PHPJasper.
rm -rf "${new}/docs" "${new}/examples"
chmod +x "${new}/bin/jasperstarter"

# Keep the current installation until the new one is in place.
if [ -e "$target" ]; then
    mv "$target" "${tmp}/previous"
fi
if ! mv "$new" "$target"; then
    if [ -e "${tmp}/previous" ] && ! mv "${tmp}/previous" "$target"; then
        # Do not delete the previous installation with the temporary folder.
        trap - EXIT
        echo "error: cannot install in ${target} and cannot restore it;" \
            "the previous installation is in ${tmp}/previous" >&2
        exit 1
    fi
    echo "error: cannot install in ${target}; the previous installation is kept" >&2
    exit 1
fi
echo "Installed JasperStarter ${version} in bin/${folder}"

if command -v java >/dev/null 2>&1; then
    "${target}/bin/jasperstarter" --version || echo "warning: jasperstarter did not start (Java 17 or later is necessary)" >&2
else
    echo "warning: java not found; JasperStarter needs Java 17 or later" >&2
fi
