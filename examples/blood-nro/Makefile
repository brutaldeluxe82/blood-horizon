TARGET := blood-hello
BLOOD ?= $(HOME)/.blood/toolchains/v0.0.26-horizon/blood
BLOOD_STD_STORE ?= $(HOME)/.blood/toolchains/v0.0.26-horizon/std-store
BLOOD_CC ?= /usr/bin/clang-19
BLOOD_CPU ?= generic
BLOOD_ENTRY := switchhello.main
NRO := $(TARGET).nro
UAM ?= /opt/devkitpro/tools/bin/uam
ROMFS := $(CURDIR)/romfs
VSH := $(ROMFS)/shaders/game_vsh.dksh
FSH := $(ROMFS)/shaders/game_fsh.dksh
HORIZON_SRCS := $(wildcard ../../horizon/*.blood) $(wildcard ../../workspace.blood)

.PHONY: all check test clean

all: $(NRO)

$(VSH): shaders/game_vsh.glsl
	@mkdir -p $(dir $@)
	$(UAM) -s vert -o $@ $<

$(FSH): shaders/game_fsh.glsl
	@mkdir -p $(dir $@)
	$(UAM) -s frag -o $@ $<

# Native Horizon target: Clang emits AArch64 objects; Blood links and packages the
# NRO through devkitA64/libnx/deko3d (no C bootstrap, no staticlib, no shims).
$(NRO): package.blood main.blood $(HORIZON_SRCS) $(VSH) $(FSH)
	BLOOD_STD_STORE=$(BLOOD_STD_STORE) BLOOD_CC=$(BLOOD_CC) BLOOD_CPU=$(BLOOD_CPU) \
		BLOOD_HORIZON_ROMFS=$(ROMFS) \
		$(BLOOD) build $(BLOOD_ENTRY) --release --target horizon-arm64 -o $@

check:
	BLOOD_STD_STORE=$(BLOOD_STD_STORE) $(BLOOD) check

test:
	BLOOD_STD_STORE=$(BLOOD_STD_STORE) $(BLOOD) test

clean:
	rm -rf build $(NRO) $(ROMFS)/shaders
