slides.pdf: README.md theme/yp-summit.css
	marp --theme-set theme/yp-summit.css --allow-local-files --pdf README.md -o $@
