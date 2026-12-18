return {
	"nvim-mini/mini.icons",
	lazy = true,
	opts = {},
	init = function()
		-- Plugins that only know nvim-web-devicons (grapple) get mini.icons through this shim.
		package.preload["nvim-web-devicons"] = function()
			require("mini.icons").mock_nvim_web_devicons()
			return package.loaded["nvim-web-devicons"]
		end
	end,
}
