TARGET := bounce
BLOOD ?= $(HOME)/.blood/toolchains/v0.0.26-horizon/blood
BLOOD_STD_STORE ?= $(HOME)/.blood/toolchains/v0.0.26-horizon/std-store
BLOOD_CC ?= /usr/bin/clang-19
BLOOD_CPU ?= generic
NRO := $(TARGET).nro
HORIZON_SRCS := $(wildcard ../../horizon/*.blood) $(wildcard ../../workspace.blood)

.PHONY: all check test clean

all: $(NRO)

$(NRO): package.blood main.blood $(HORIZON_SRCS)
	BLOOD_STD_STORE=$(BLOOD_STD_STORE) BLOOD_CC=$(BLOOD_CC) BLOOD_CPU=$(BLOOD_CPU) \
		$(BLOOD) build bounce.main --release --target horizon-arm64 -o $@

check:
	BLOOD_STD_STORE=$(BLOOD_STD_STORE) $(BLOOD) check

test:
	BLOOD_STD_STORE=$(BLOOD_STD_STORE) $(BLOOD) test

clean:
	rm -rf build $(NRO)
