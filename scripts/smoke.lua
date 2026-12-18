-- End-to-end config check: LSP attach, treesitter, format-on-save, startup errors, deprecations.
-- Usage: nvim --headless -c "luafile scripts/smoke.lua"   (exits 1 on failure)
-- Run after `:Lazy update`; if it fails, `:Lazy restore` rolls back to lazy-lock.json.

local LSP_TIMEOUT_MS = 90000

local root = vim.fn.tempname()
local config_dir = vim.fn.stdpath("config")
local failures, warnings = {}, {}

local function log(msg)
	io.stdout:write(msg .. "\n")
end

local function fail(msg)
	table.insert(failures, msg)
	log("  FAIL " .. msg)
end

local function pass(msg)
	log("  ok   " .. msg)
end

local fixtures = {
	["lua/init.lua"] = { "local   x={1}", "return x" },
	["py/pyproject.toml"] = { "[project]", 'name = "smoke"', 'version = "0.0.0"' },
	["py/main.py"] = { "def f(x: int) -> int:", "    return x" },
	["go/go.mod"] = { "module smoke", "", "go 1.22" },
	["go/main.go"] = { "package main", "", "func main() {", '\tfmt.Println("hi")', "}" },
	["ts/package.json"] = { '{ "name": "smoke" }' },
	["ts/main.ts"] = { "export const x: number = 1;" },
	["rust/Cargo.toml"] = { "[package]", 'name = "smoke"', 'version = "0.1.0"', 'edition = "2021"' },
	["rust/src/main.rs"] = { "fn main() {}" },
	["c/main.c"] = { "int main(void) { return 0; }" },
	["sh/run.sh"] = { "#!/usr/bin/env bash", "echo hi" },
	["docker/Dockerfile"] = { "FROM alpine" },
	["yaml/config.yaml"] = { "key: value" },
}

-- `requires`: external toolchain the server needs; the case is skipped when it is absent.
local lsp_cases = {
	{ file = "lua/init.lua", lang = "lua", lsp = { "lua_ls" } },
	{ file = "py/main.py", lang = "python", lsp = { "basedpyright", "ruff" } },
	{ file = "go/main.go", lang = "go", lsp = { "gopls" }, requires = "go" },
	{ file = "ts/main.ts", lang = "typescript", lsp = { "vtsls" }, requires = "node" },
	{ file = "ts/package.json", lang = "json", lsp = { "jsonls" }, requires = "node" },
	{ file = "rust/src/main.rs", lang = "rust", lsp = { "rust-analyzer" }, requires = "rust-analyzer" },
	{ file = "rust/Cargo.toml", lang = "toml", lsp = { "taplo" } },
	{ file = "c/main.c", lang = "c", lsp = { "clangd" } },
	{ file = "sh/run.sh", lang = "bash", lsp = { "bashls" }, requires = "node" },
	{ file = "docker/Dockerfile", lang = "dockerfile", lsp = { "dockerls" }, requires = "node" },
	{ file = "yaml/config.yaml", lang = "yaml", lsp = { "yamlls" }, requires = "node" },
}

local format_cases = {
	{ file = "lua/init.lua", expect = "local x = { 1 }", desc = "stylua" },
	{ file = "go/main.go", expect = 'import "fmt"', desc = "goimports adds missing import", requires = "go" },
}

local function path(rel)
	return root .. "/" .. rel
end

local function client_names(buf)
	return vim.iter(vim.lsp.get_clients({ bufnr = buf }))
		:map(function(c)
			return c.name
		end)
		:totable()
end

local function has_all(have, want)
	return vim.iter(want):all(function(name)
		return vim.list_contains(have, name)
	end)
end

local function skipped(case)
	if case.requires and vim.fn.executable(case.requires) == 0 then
		table.insert(warnings, ("skipped %s: `%s` not installed"):format(case.file, case.requires))
		log("  skip " .. case.file .. " (no " .. case.requires .. ")")
		return true
	end
	return false
end

local function setup()
	for rel, lines in pairs(fixtures) do
		vim.fn.mkdir(vim.fs.dirname(path(rel)), "p")
		vim.fn.writefile(lines, path(rel))
	end
	vim.system({ "git", "init", "-q", root }):wait()

	-- Headless Nvim never attaches a UI, so lazy.nvim's VeryLazy event would not fire.
	vim.api.nvim_exec_autocmds("UIEnter", {})
	vim.wait(500)

	local notify = vim.notify
	vim.notify = function(msg, level, opts)
		if level and level >= vim.log.levels.ERROR then
			fail("notify: " .. tostring(msg))
		end
		return notify(msg, level, opts)
	end
end

local function check_lsp_and_treesitter()
	log("==> LSP + treesitter")
	for _, case in ipairs(lsp_cases) do
		if not skipped(case) then
			vim.cmd.edit(path(case.file))
			local buf = vim.api.nvim_get_current_buf()
			vim.wait(LSP_TIMEOUT_MS, function()
				return has_all(client_names(buf), case.lsp)
			end, 200)

			local have = client_names(buf)
			if has_all(have, case.lsp) then
				pass(("%s: lsp %s"):format(case.file, table.concat(case.lsp, ",")))
			else
				fail(
					("%s: expected lsp [%s], got [%s]"):format(
						case.file,
						table.concat(case.lsp, ","),
						table.concat(have, ",")
					)
				)
			end

			if vim.treesitter.highlighter.active[buf] then
				pass(case.file .. ": treesitter " .. case.lang)
			else
				fail(case.file .. ": treesitter highlighting not active")
			end
		end
	end
end

local function check_formatting()
	log("==> format on save")
	for _, case in ipairs(format_cases) do
		if not skipped(case) then
			vim.cmd.edit(path(case.file))
			vim.cmd("silent write")
			local content = vim.fn.readfile(path(case.file))
			if vim.list_contains(content, case.expect) then
				pass(case.file .. ": " .. case.desc)
			else
				fail(
					("%s: expected line %q after save, got:\n    %s"):format(
						case.file,
						case.expect,
						table.concat(content, "\n    ")
					)
				)
			end
		end
	end
end

-- Exercises event-driven code paths (deprecations only fire when the code actually runs).
local function check_editing()
	log("==> editing events")
	vim.cmd.edit(path("lua/init.lua"))
	vim.cmd("normal! yyp")
	vim.cmd("silent normal! u")
	pass("yank/put autocmds ran")
end

local function check_messages()
	log("==> messages")
	local errors = vim.iter(vim.split(vim.fn.execute("messages"), "\n"))
		:filter(function(line)
			return line:match("^E%d+:") or line:match("[Ee]rror")
		end)
		:totable()
	if #errors == 0 then
		pass("no errors in :messages")
	end
	for _, line in ipairs(errors) do
		fail("message: " .. line)
	end
end

-- Deprecations raised from this config fail; those raised inside plugins are reported only.
local function check_deprecations()
	log("==> deprecations")
	vim.cmd("silent checkhealth vim.deprecated")
	local buf = vim.api.nvim_get_current_buf()
	vim.wait(10000, function()
		return vim.iter(vim.api.nvim_buf_get_lines(buf, 0, -1, false)):any(function(l)
			return l:match("^vim%.deprecated:")
		end)
	end)
	vim.wait(1000)

	local current
	local function flush()
		if not current then
			return
		end
		local own = vim.iter(current.frames):any(function(f)
			return f:find(config_dir, 1, true) and not f:find("/scripts/smoke.lua", 1, true)
		end)
		local source = current.frames[1] or "unknown"
		if own then
			fail(current.title .. " (" .. source .. ")")
		else
			table.insert(warnings, current.title .. " (" .. vim.trim(source) .. ")")
		end
		current = nil
	end

	for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
		local title = line:match("WARNING (.+)$")
		if title then
			flush()
			current = { title = title, frames = {} }
		elseif current and line:match("^%s+/") then
			table.insert(current.frames, line)
		end
	end
	flush()
	pass("checked vim.deprecated")
end

local function report()
	log("")
	for _, w in ipairs(warnings) do
		log("warn: " .. w)
	end
	if #failures > 0 then
		log(("SMOKE FAILED: %d failure(s)"):format(#failures))
		vim.cmd("cquit 1")
	else
		log("SMOKE PASSED")
		vim.cmd("qa!")
	end
end

local ok, err = xpcall(function()
	setup()
	check_lsp_and_treesitter()
	check_formatting()
	check_editing()
	check_messages()
	check_deprecations()
end, debug.traceback)
if not ok then
	fail("smoke script error: " .. err)
end
report()
