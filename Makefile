SLIDE_DECK = CSVW-Einführung für Linked Data Barcamp.md
CONFIG = ./marp.config.js
MARP = marp -c $(CONFIG)

HTML_OUTPUT = $(SLIDE_DECK:.md=.html)
PDF_OUTPUT = $(SLIDE_DECK:.md=.pdf)
PPTX_OUTPUT = $(SLIDE_DECK:.md=.pptx)

.PHONY: all html pdf pptx watch server preview clean help

all: html

html:
	$(MARP) "$(SLIDE_DECK)"

pdf:
	$(MARP) --pdf --pdf-notes --pdf-outlines "$(SLIDE_DECK)" --allow-local-files 

pptx:
	$(MARP) --pptx "$(SLIDE_DECK)"

watch:
	$(MARP) -w "$(SLIDE_DECK)"

server:
	$(MARP) -s .

preview:
	$(MARP) -p "$(SLIDE_DECK)"

clean:
	rm -f "$(HTML_OUTPUT)" "$(PDF_OUTPUT)" "$(PPTX_OUTPUT)"

help:
	@echo "Available targets:"
	@echo "  make          - Generate HTML (default)"
	@echo "  make html     - Generate HTML presentation"
	@echo "  make pdf      - Generate PDF with notes and bookmarks"
	@echo "  make pptx     - Generate PowerPoint presentation"
	@echo "  make watch    - Watch mode with auto-rebuild"
	@echo "  make server   - Start HTTP server for on-demand conversion"
	@echo "  make preview  - Open preview window with live reload"
	@echo "  make clean    - Remove generated files"
