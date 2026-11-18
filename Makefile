slides.pdf: README.md theme/yp-summit.css
	nix develop --command marp --theme-set theme/yp-summit.css --allow-local-files --pdf README.md -o $@
