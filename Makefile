SHELL := /usr/bin/env bash
PROJECT := b13-os-final
DIST := dist

.PHONY: lint package tree clean

lint:
	./scripts/dev-lint.sh

package:
	rm -rf $(DIST)
	mkdir -p $(DIST)
	zip -r $(DIST)/$(PROJECT).zip . -x './.git/*' './dist/*' './*.img*' './reports/*'

tree:
	find . -maxdepth 4 -type f | sort

clean:
	rm -rf $(DIST) reports
