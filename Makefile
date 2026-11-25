.PHONY: watch

watch:
	nix develop --command marp --theme-set theme/yp-summit.css --allow-local-files --pdf --watch README.md -o slides.pdf

slides.pdf: README.md theme/yp-summit.css
	nix develop --command marp --theme-set theme/yp-summit.css --allow-local-files --pdf README.md -o $@
