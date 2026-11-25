.DEFAULT_GOAL := all

.PHONY: all watch

all: slides.pdf slides-dark.pdf

watch:
	nix develop --command marp --theme-set theme/yp-summit.css --allow-local-files --pdf --watch README.md -o slides.pdf

slides.pdf: README.md theme/yp-summit.css
	nix develop --command marp --theme-set theme/yp-summit.css --allow-local-files --pdf README.md -o $@

slides-dark.pdf: README.md theme/yp-summit.css theme/yp-summit-dark.css
	nix develop --command marp --theme-set theme/yp-summit.css --theme theme/yp-summit-dark.css --allow-local-files --pdf README.md -o $@
