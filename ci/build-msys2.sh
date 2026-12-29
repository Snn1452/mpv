#!/bin/bash -e

. ./ci/build-common.sh

args=(
  -D{amf,cdda,d3d-hwaccel,d3d11,dvda,dvdnav,jpeg,lcms2,libarchive}=enabled
  -D{libbluray,lua,shaderc,spirv-cross,uchardet,vapoursynth}=enabled
  -D{egl-angle-lib,egl-angle-win32,pdf-build,rubberband,win32-smtc}=enabled
)

if [[ -n "$ASAN" ]]; then
    args+=(
      -Db_sanitize=address,undefined
    )
fi

if [[ -n "$AUTO_VAR_INIT" ]]; then
    args+=(
        -Dc_args="-ftrivial-auto-var-init=$AUTO_VAR_INIT"
        -Dcpp_args="-ftrivial-auto-var-init=$AUTO_VAR_INIT"
    )
fi

echo "::group::Building subrandr"
build_subrandr "/$SYS"
echo "::endgroup::"
args+=(-Dsubrandr=enabled)

meson_args=()
if [[ -n "${MESON_BUILD_TYPE:-}" ]]; then
    meson_args+=(--buildtype="$MESON_BUILD_TYPE")
fi

meson setup build "${meson_args[@]}" $common_args "${args[@]}"

if [[ -n "${MPV_BUILD_TARGETS:-}" ]]; then
    read -r -a targets <<< "$MPV_BUILD_TARGETS"
    meson compile -C build "${targets[@]}"
else
    meson compile -C build
fi

./build/mpv.com -v --no-config
