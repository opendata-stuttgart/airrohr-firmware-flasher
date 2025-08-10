UI_FILES = $(wildcard gui/*.ui)
TS_FILES = $(wildcard i18n/*.ts)
PY_FILES = $(wildcard *.py) $(wildcard gui/*.py) $(wildcard airrohrFlasher/*.py)

UI_COMPILED = $(UI_FILES:.ui=.py)
TS_COMPILED = $(TS_FILES:.ts=.qm)

# Use uv-managed Python 3.9 virtual environment
.PHONY: venv
venv:
	uv venv --python 3.9 .venv

# Always use the local virtualenv's python
PY := .venv/bin/python

%.py: %.ui
	pyuic5 $< -o $@

%.qm: %.ts
	lrelease $<

all: $(UI_COMPILED) $(TS_COMPILED)

clean:
	rm $(UI_COMPILED)
	rm $(TS_COMPILED)

run: all
	$(PY) airrohr-flasher.py

# Updates all translation files in i18n/ directory
i18n-update: $(UI_COMPILED)
	@for f in $(TS_FILES) ; do \
		pylupdate5 $(PY_FILES) -ts $$f -verbose; \
	done

deps: venv
	uv pip install -r requirements.txt --python $(PY)

# Here go platform-specific buildsteps
UNAME_S := $(shell uname -s)

ifeq ($(UNAME_S),Darwin)
PLATFORM_DEPS := assets/logo.icns
assets/logo.icns: assets/logo.png
	deploy/mkicns $<
endif

dist: all $(PLATFORM_DEPS)
	$(PY) -m PyInstaller -y airrohr-flasher.spec

dmg: dist
	dmgbuild -s deploy/dmgbuild_settings.py -D app=dist/Sensor.Community\ Airrohr\ Flasher.app "Sensor.Community Airrohr Flasher" dist/airrohr-flasher.dmg
