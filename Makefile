##
# Copyright 2025-2026 Charles Y. Choi
#
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.

# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.

# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

##
# Install Instructions

# 1. If desired, override INSTALL_DIR and optionally ELISP_DIR to preferred
#    locations.
# 2. Run `make install` to install `recent-rgrep` in INSTALL_DIR and
#    `recent-rgrep.el` in ELISP_DIR

INSTALL_DIR:=$(HOME)/bin

# Edit ELISP_DIR to directory to store recent-rgrep.el
ELISP_DIR:=$(HOME)/emacs

TIMESTAMP := $(shell /bin/date "+%Y%m%d_%H%M%S")

EXEC_NAME=recent-rgrep
EXEC_SRC=$(EXEC_NAME).sh

LISP_DIR=.
MAIN_EL=$(realpath $(LISP_DIR)/$(EXEC_NAME).el)

VERSION := $(shell ./scripts/read-version.sh $(MAIN_EL))
# BUMP_LEVEL: major|minor|patch|prerelease|build
BUMP_LEVEL=patch
VERSION_BUMP := $(shell python -m semver bump $(BUMP_LEVEL) $(VERSION))
VERSION_LAST_TAG := $(shell git tag --sort=-creatordate | head -n 1)

$(INSTALL_DIR):
	mkdir $(INSTALL_DIR)

.PHONY: install
install: install-sh install-el

.PHONY: install-sh
install-sh: $(INSTALL_DIR)/$(EXEC_NAME)

$(INSTALL_DIR)/$(EXEC_NAME): $(INSTALL_DIR) $(EXEC_SRC)
	cp -f $(EXEC_SRC) $(INSTALL_DIR)/$(EXEC_NAME)
	chmod uog+x $(INSTALL_DIR)/$(EXEC_NAME)

.PHONY: uninstall
uninstall: uninstall-sh uninstall-el

.PHONY: uninstall-sh
uninstall-sh:
	rm $(INSTALL_DIR)/$(EXEC_NAME)

.PHONY: install-el
install-el: $(ELISP_DIR)/$(EXEC_NAME).el

$(ELISP_DIR)/$(EXEC_NAME).el: $(EXEC_NAME).el
	cp $(EXEC_NAME).el $(ELISP_DIR)

.PHONY: uninstall-el
uninstall-el:
	rm $(ELISP_DIR)/$(EXEC_NAME).el

.PHONY:						\
bump-pkg					\
bump						\
checkout-development				\
checkout-main					\
sync-development-with-main			\
version						\
new-sprint					\
new-branch					\
create-merge-development-branch			\
create-pr					\
create-patch-pr					\
create-release-pr				\
create-release-tag				\
create-gh-release				\
status

## Bump Patch Version
bump-pkg:
	sed -i 's/;; Package-Version: $(VERSION)/;; Package-Version: $(VERSION_BUMP)/' $(MAIN_EL)
	sed -i 's/VERSION=$(VERSION)/VERSION=$(VERSION_BUMP)/' $(EXEC_SRC)

# bump-pkg-info: VERSION_BUMP:=$(shell python -m semver nextver $(VERSION) $(BUMP_LEVEL))

bump: bump-pkg
	git commit -m 'Bump version to $(VERSION_BUMP)' $(MAIN_EL) $(EXEC_SRC)
	git push

checkout-development:
	git checkout development
	git branch --set-upstream-to=origin/development development
	git fetch origin --prune
	git pull

checkout-main:
	git checkout main
	git branch --set-upstream-to=origin/main main
	git fetch origin --prune
	git pull

sync-development-with-main: checkout-main checkout-development
	git merge main

version:
	echo $(VERSION)

new-sprint: VERSION_BUMP:=$(shell python -m semver nextver $(VERSION) prerelease)
new-sprint: sync-development-with-main bump

ifdef BRANCH
new-branch: checkout-development
	git checkout -b $(BRANCH)
	git push -u origin $(BRANCH)
endif

create-merge-development-branch: checkout-development
	git checkout -b merge-development-to-main-$(TIMESTAMP)
	git push --set-upstream origin merge-development-to-main-$(TIMESTAMP)

## Create GitHub pull request for development
create-pr:
	gh pr create --base development --fill

create-patch-pr:
	gh pr create --base main --fill

## Create GitHub pull request for release
create-release-pr: create-merge-development-branch
	gh pr create --base main \
--title "Merge development to main $(TIMESTAMP)" \
--fill-verbose

create-release-tag: checkout-main bump
	git tag $(VERSION_BUMP)
	git push origin $(VERSION_BUMP)

create-gh-release: VERSION_BUMP:=$(shell python -m semver nextver $(VERSION) $(BUMP_LEVEL))
create-gh-release: create-release-tag
	gh release create --draft --title v$(VERSION_BUMP) --generate-notes $(VERSION_BUMP)

status:
	git status
