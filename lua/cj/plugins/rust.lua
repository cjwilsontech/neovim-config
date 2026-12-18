-- Uses rust-analyzer from the rustup toolchain (`rustup component add rust-analyzer`), not Mason:
-- a version mismatch between rust-analyzer and the project toolchain causes subtle bugs.
return {
	"mrcjkb/rustaceanvim",
	version = "^9",
	lazy = false, -- lazy-loads itself per filetype
}
