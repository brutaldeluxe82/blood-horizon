# blood-horizon

Native Nintendo Switch homebrew library for [Blood](https://github.com/anomalyco/blood), built on
our `horizon-arm64` compiler fork (`brutaldeluxe82/blood`, branch `feature/horizon-arm64`).

- `horizon/` — the library package: deko3d presenter (embedded default blit shader or custom
  shader bytes), input/applet snapshot, framebuffer drawing primitives, audio engine, RomFS/SD
  save helpers, UDP LAN peer codec, raw libnx/deko3d bindings. API and consumer setup in
  [`horizon/README.md`](horizon/README.md).
- `examples/bounce/` — ~140-line minimal game using the default blit shader (no romfs/uam).
- `examples/blood-nro/` — `blood-hello`, the full synthwave starfighter demo (custom romfs
  shader, enemies/shots/HUD, audio, LAN peer, SD high score).
- `workspace.blood` — Blood workspace grouping the library and examples for development.

## Build

Needs the pinned Horizon Blood toolchain and devkitPro (`/opt/devkitpro`):

```sh
export BLOOD_STD_STORE=$HOME/.blood/toolchains/v0.0.26-horizon/std-store
$HOME/.blood/toolchains/v0.0.26-horizon/blood check   # whole workspace
$HOME/.blood/toolchains/v0.0.26-horizon/blood test

make -C examples/bounce       # -> examples/bounce/bounce.nro
make -C examples/blood-nro    # -> examples/blood-nro/blood-hello.nro
```

Games in other repositories include this repo as a pinned git submodule (Blood refuses
`std.Unsafe` in fetched packages, so the library must be a local workspace member — see
[`horizon/README.md`](horizon/README.md#using-it-from-a-game)); copy `examples/bounce/Makefile`
and `package.blood` as the starting point.

## On the console

Open Sphaira → Netloader on the Switch and send the NRO from nexus:

```sh
/opt/devkitpro/tools/bin/nxlink -a <switch-ip> -s examples/bounce/bounce.nro
```
