-- Synchronously installs plugins (pinned by lazy-lock.json), treesitter parsers and Mason tools.
-- Usage: nvim --headless -c "luafile scripts/bootstrap.lua"
-- Tool lists are read from plugin specs, so this never drifts from the config.

local TIMEOUT_MS = 15 * 60 * 1000

local function log(msg)
	io.stdout:write(msg .. "\n")
end

local function plugin_opts(name)
	local plugin = require("lazy.core.config").plugins[name]
	return require("lazy.core.plugin").values(plugin, "opts", false)
end

local function bootstrap()
	log("==> plugins")
	require("lazy").restore({ wait = true, show = false })
	require("lazy").clean({ wait = true, show = false })

	log("==> treesitter parsers")
	local parsers = plugin_opts("nvim-treesitter").ensure_installed
	if not require("nvim-treesitter").install(parsers, { summary = true }):wait(TIMEOUT_MS) then
		error("treesitter install failed or timed out")
	end

	log("==> mason tools")
	local registry = require("mason-registry")
	local refreshed = false
	registry.refresh(function()
		refreshed = true
	end)
	vim.wait(60000, function()
		return refreshed
	end)

	local to_package = require("mason-lspconfig").get_mappings().lspconfig_to_package
	local packages = {}
	for _, name in ipairs(plugin_opts("mason-tool-installer.nvim").ensure_installed) do
		local pkg = registry.get_package(to_package[name] or name)
		table.insert(packages, pkg)
		if not pkg:is_installed() and not pkg:is_installing() then
			log("    installing " .. pkg.name)
			pkg:install()
		end
	end
	vim.wait(TIMEOUT_MS, function()
		return vim.iter(packages):all(function(pkg)
			return not pkg:is_installing()
		end)
	end, 1000)

	local missing = vim.iter(packages)
		:filter(function(pkg)
			return not pkg:is_installed()
		end)
		:map(function(pkg)
			return pkg.name
		end)
		:totable()
	if #missing > 0 then
		error("mason packages failed to install: " .. table.concat(missing, ", "))
	end

	if vim.fn.executable("rust-analyzer") == 0 then
		log("note: rust-analyzer not found; run `rustup component add rust-analyzer`")
	end
end

local ok, err = xpcall(bootstrap, debug.traceback)
if ok then
	log("bootstrap complete")
	vim.cmd("qa!")
else
	io.stderr:write("bootstrap failed: " .. err .. "\n")
	vim.cmd("cquit 1")
end
