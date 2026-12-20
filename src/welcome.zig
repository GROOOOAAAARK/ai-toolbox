const std = @import("std");
const File = std.Io.File;

/// Shown when the program is run with no CLI arguments (before zig-cli).
pub fn print(io: std.Io) File.Writer.Error!void {
    const out = File.stdout();
    try File.writeStreamingAll(out, io, banner ++ "\n\n" ++ help);
}

const banner =
    \\     _    ___     _____            _     _
    \\    / \  |_ _|   |_   _|___  _ __ | |__ | | _____  __
    \\   / _ \  | |      | | / _ \| '_ \| | | | |/ _ \ \ / /
    \\  / ___ \ | |      | || (_) | | | | |_| | |  __/\ V /
    \\ /_/   \_\___|     |_| \___/|_| |_|\___/|_|\___| \_/
;

const help =
    \\Install skills, MCP templates, and agent souls for Claude Code and Cursor.
    \\
    \\Usage:
    \\  ai-toolbox skill [NAME] [--local] [--branch <branch>]
    \\  ai-toolbox mcp   [NAME] [--local] [--branch <branch>]
    \\  ai-toolbox soul  [NAME] [--local] [--branch <branch>]
    \\
    \\Examples:
    \\  ai-toolbox skill coding/review
    \\  ai-toolbox mcp github --branch trunk
    \\
    \\Run `ai-toolbox --help` for full options.
;
