PKG_CODE="SSTchkeen"
VERSION="2026.11.03"
CK_COMMIT="5a7665e80b19d7f0dedbc3806bfc20f0925ae38f"
URL="https://codeload.github.com/jamesfmackenzie/chocolatekeen/tar.gz/${CK_COMMIT}"
SHA256="fce11949c3c1867ec30af1c9c9ba21cef8de5d92acb7a6ee674d4264d49c5035"

build_chocolate_keen() {
    banner "Building: chocolate-keen ${VERSION}"
    local dest="${STAGING}/chocolate-keen"
    local src="${WORK}/chocolatekeen-${CK_COMMIT}"
    local recipe="${PACKAGES_DIR}/chocolate-keen"
    ensure_deps chocolate-keen
    download "$URL" "${SOURCES}/chocolate-keen-${VERSION}.tar.gz"
    verify_sha256 "${SOURCES}/chocolate-keen-${VERSION}.tar.gz" "$SHA256"
    rm -rf "$src" "$dest"
    tar xf "${SOURCES}/chocolate-keen-${VERSION}.tar.gz" -C "$WORK"
    patch -d "$src" -p1 < "$recipe/patches/sparc-tcx.patch" || return 1
    # Avoid executing the target sdl2-config with host paths baked into it.
    local sdlconfig="$src/sdl2-cross-config"
    cat > "$sdlconfig" <<EOF
#!/bin/sh
case "\$1" in
--cflags) echo '-I${SYSROOT}${PREFIX}/include/SDL2 -D_REENTRANT' ;;
--libs) echo '-L${SYSROOT}${PREFIX}/lib -lSDL2 -lsocket -lnsl -lposix4 -lm' ;;
*) exit 1 ;;
esac
EOF
    chmod 755 "$sdlconfig"
    mkdir -p "$src/build/linux/obj"
    cd "$src/build/linux"
    logged_make "${LOGS}/chocolate-keen-make.log" -j"${NPROC}" USE_OPENGL=0 \
        CXX="$CC" SDLCONFIG="$sdlconfig" \
        CXXFLAGS="${COMMON_CFLAGS} ${COMMON_CPPFLAGS} -D__EXTENSIONS__" \
        LDFLAGS="${COMMON_LDFLAGS} ${COMMON_LIBS}"
    mkdir -p "$dest${PREFIX}/bin" "$dest${PREFIX}/share/chocolate-keen" \
        "$dest${PREFIX}/libexec/chocolate-keen"
    cp chocolate-keen "$dest${PREFIX}/bin/chocolate-keen"
    cp -R "$src/data/GAMEDATA" "$dest${PREFIX}/share/chocolate-keen/"
    printf 'output=surface\nfullscreen=false\nemulatedgfx=ega\naudiorate=22050\nvsync=false\n' \
        > "$dest${PREFIX}/share/chocolate-keen/chocolate-keen.cfg"
    cp "$recipe/run-tcx-chocolate" "$dest${PREFIX}/libexec/chocolate-keen/"
    cat > "$dest${PREFIX}/bin/chocolate-keen-tcx" <<EOF
#!/bin/ksh
cd "${PREFIX}/share/chocolate-keen" || exit 1
exec "${PREFIX}/libexec/chocolate-keen/run-tcx-chocolate" "\$@"
EOF
    cat > "$dest${PREFIX}/bin/keen1" <<EOF
#!/bin/ksh
exec "${PREFIX}/bin/chocolate-keen-tcx" -startkeen1 "\$@"
EOF
    chmod 755 "$dest${PREFIX}/bin/"* "$dest${PREFIX}/libexec/chocolate-keen/"*
    pkg_staging "$PKG_CODE" "$VERSION" "$dest" "$recipe"
}
