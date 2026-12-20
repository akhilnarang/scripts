check:
	shellcheck --exclude=SC1090,SC1091 $$(cat files)

.PHONY: check
