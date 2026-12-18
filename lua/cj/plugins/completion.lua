return {
	"saghen/blink.cmp",
	version = "1.*",
	opts = {
		-- "default" preset: <C-y> accept, <C-n>/<C-p> select, <C-space> open.
		keymap = { preset = "default" },
		completion = {
			documentation = { auto_show = true },
		},
		sources = {
			default = { "lazydev", "lsp", "path", "snippets", "buffer" },
			providers = {
				lazydev = {
					name = "LazyDev",
					module = "lazydev.integrations.blink",
					score_offset = 100,
				},
			},
		},
		fuzzy = { implementation = "prefer_rust_with_warning" },
	},
	opts_extend = { "sources.default" },
}
