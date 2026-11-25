.DEFAULT_GOAL := all

.PHONY: all watch init-lua

all: examples/init.lua slides.pdf slides-dark.pdf

init-lua: examples/init.lua

examples/init.lua: README.md scripts/generate-init.sh
	scripts/generate-init.sh

watch:
	scripts/generate-init.sh --watch & \
	init=$$!; \
	nix develop --command marp --theme-set theme/yp-summit.css --allow-local-files --pdf --watch README.md -o slides.pdf & \
	light=$$!; \
	nix develop --command marp --theme-set theme/yp-summit.css --theme theme/yp-summit-dark.css --allow-local-files --pdf --watch README.md -o slides-dark.pdf & \
	dark=$$!; \
	trap 'kill $$init $$light $$dark 2>/dev/null || true' EXIT INT TERM; \
	wait $$light; \
	light_status=$$?; \
	wait $$dark; \
	dark_status=$$?; \
	test $$light_status -eq 0 && test $$dark_status -eq 0

slides.pdf: README.md theme/yp-summit.css
	nix develop --command marp --theme-set theme/yp-summit.css --allow-local-files --pdf README.md -o $@

slides-dark.pdf: README.md theme/yp-summit.css theme/yp-summit-dark.css
	nix develop --command marp --theme-set theme/yp-summit.css --theme theme/yp-summit-dark.css --allow-local-files --pdf README.md -o $@
