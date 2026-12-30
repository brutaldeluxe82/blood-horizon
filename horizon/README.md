# horizon

Native Nintendo Switch homebrew library for Blood (target `horizon-arm64`). It wraps the
libnx/deko3d FFI boundary and gives a game a CPU RGBA8888 framebuffer, deko3d presentation,
input, drawing primitives, an audout audio engine, RomFS/SD save helpers and a LAN peer codec.

## Using it from a game

Blood only allows a **local** workspace package — not a fetched `.Git` dependency — to hold
`std.Unsafe` (raw pointers, `Ptr.read`/`write`), and `std.Unsafe` is what an FFI library
needs. So a game includes this repository in its own repo (git submodule or subtree) and
depends on the library by path. From the game repo root:

```sh
git submodule add https://github.com/brutaldeluxe82/blood-horizon.git blood-horizon
git -C blood-horizon checkout v0.1.0      # pin a tag; bump deliberately
```

Layout (the game package at the repo root, the library at `blood-horizon/horizon/`):

```
mygame/
  workspace.blood   Workspace { members: ["blood-horizon/horizon", "."] }
  package.blood
  main.blood
  Makefile          copied from blood-horizon/examples/bounce/Makefile
  blood-horizon/    submodule of this repository
```

`package.blood`:

```blood
Package {
    name: "mygame"
    entry: "mygame.main"
    deps: [
        Dep { name: "horizon", source: .Path { path: "blood-horizon/horizon" }, allow_ffi: true }
    ]
    ffi: Ffi {}
}
```

The examples in this repository are workspace members instead, so they depend on the library
by path (`.Path { path: "../../horizon" }`, see `examples/bounce/package.blood`).

`allow_ffi` + `ffi: Ffi {}` unlock the library's FFI services and `std.Unsafe` in the game.
At the game's `main`, provide the services it uses (all of them, or just the ones your
functions need):

```blood
pub fn main() -> u8 {
    provide {
        horizon.SwitchSys,
        horizon.SwitchLibc,
        horizon.DekoSys,
        horizon.SwitchAudio,
        horizon.SwitchFs,
        horizon.SwitchNet,
        std.Unsafe,
    } { run() }
}
```

Functions that touch hardware list those services in `needs { ... }`. Pure drawing/math and
the packet/save-record codecs need nothing.

## Building

Use the pinned toolchain and devkitPro (already installed at `/opt/devkitpro`):

```sh
export BLOOD_STD_STORE=$HOME/.blood/toolchains/v0.0.26-horizon/std-store
BLOOD=$HOME/.blood/toolchains/v0.0.26-horizon/blood
BLOOD_CC=/usr/bin/clang-19 BLOOD_CPU=generic \
  $BLOOD build mygame.main --release --target horizon-arm64 -o mygame.nro
```

From the workspace root, `blood check` and `blood test` cover every member. Games have a tiny
Makefile (see `../examples/bounce/Makefile`) with `all`, `check`, `test` and `clean` targets.

### Shaders

`horizon.Presenter.new(width, height)` works with no romfs: a default fullscreen blit shader is
compiled into the library (`default_shaders.blood`, regenerate with
`tools/embed_default_shaders.sh` after editing `shaders/blit_*.glsl`).

For custom shaders, compile GLSL with `uam -s vert|frag -o out.dksh in.glsl` into your game's
`romfs/shaders/`, pass `BLOOD_HORIZON_ROMFS=<game>/romfs` when building, mount RomFS, read the
`.dksh` bytes and call `horizon.Presenter.new_with_shaders(width, height, vsh, fsh)`; the
fragment shader samples the framebuffer via sampler binding 0 and may read the
`horizon.ShaderParams` uniform block at binding 0. `../examples/blood-nro` is the worked example.

## API overview

- **Presenter** (`presenter.blood`): `Presenter.new` / `new_with_shaders`; per frame
  `render(pixels, ShaderParams)` or the split `begin_frame(pixels)` / `present(params)`;
  `width()` / `height()`; `shutdown()`. `pixels` is `width * height` linear RGBA8888 `u32`
  values (one row per scanline, no stride padding).
- **Input and applet** (`libnx.blood`): `padConfigureInput`-style init via
  `InputState.new()`; `InputState.poll()` returns an `Input` snapshot (`buttons`, `pressed`,
  `stick_l_x/y`, `stick_r_x/y`, `touching`, `touch_started`, `touch_x/y`) with `BUTTON_*`
  constants. Applet helpers: `applet_loop`, `applet_begin`, `applet_end`,
  `applet_report_active`. Also exposes the raw `PadState`, `TouchState`, `SwitchSys` and
  `SwitchLibc` bindings.
- **Drawing** (`draw.blood`): `rgba`, `fill_span`, `fill_circle`, `draw_line`, `glyph`,
  `draw_glyph`, `draw_text`, `draw_signed5`, `draw_unsigned6`, `text_width`, `Rgb` /
  `rgb` / `mix`, `isqrt`, `tri`, `clamp_i64`. All primitives take
  `(mut pixels, stride_px, width, height, ...)` and clip to the buffer.
- **Audio** (`audio.blood`): `AudioEngine.new()`, `start`, `pump` (call every frame),
  `play_shot`, `play_explosion`, `play_blip(freq, pan)`, `play_pause`, `play_reset`, `stop`.
  Software synthwave music + 12 voices over the 48 kHz audout queue; `SwitchAudio` bindings
  are public.
- **Filesystem** (`fs.blood`): `mount_romfs`, `unmount_romfs`, `read_romfs`, `commit_sdmc`,
  `read_save_u64(file)`, `write_save_u64(dir, file, value)`, `decode_u64_le`.
- **Wireless** (`wireless.blood`): `net_start`, `net_stop`, `configure_socket`,
  `local_scan_base`, `local_peer_id`, `encode_packet` / `decode_packet`, `send_state`,
  `poll_peer`, `peer_visible`, `PeerState`, `WIRELESS_PORT`.
- **Raw bindings** (`deko3d.blood`): `Dk*` ABI structs and `DekoSys` for games that need to
  drive deko3d directly; ABI size tests live beside the structs.

## Example: bounce

`../examples/bounce` is a ~140-line bouncing-square NRO using only the library's default blit shader.
Its Makefile needs no romfs or uam step.

- A: flip direction
- B: cycle box colour
- D-pad: nudge velocity
- Touch: drag the box
- Plus: quit

## Demo: blood-nro

`../examples/blood-nro` is the full synthwave game (scanline/chromatic romfs shader, enemies, shots,
score/HUD, audio, wireless peer, high-score save) built on this library.
