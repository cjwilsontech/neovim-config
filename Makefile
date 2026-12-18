.PHONY: bootstrap smoke

# Install plugins (from lazy-lock.json), treesitter parsers and Mason tools.
bootstrap:
	nvim --headless -c "luafile scripts/bootstrap.lua"

# End-to-end check; run after `:Lazy update`.
smoke:
	nvim --headless -c "luafile scripts/smoke.lua"
