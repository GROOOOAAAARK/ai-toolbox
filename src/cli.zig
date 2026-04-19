const std = @import("std");
const zig_cli = @import("cli");
const installer = @import("installer.zig");

var config = struct {
    name: []const u8 = "",
    local: bool = false,
    branch: []const u8 = "",
}{};

pub fn run(init: *const std.process.Init) !void {
    installer.setIo(init.io);

    var r = zig_cli.AppRunner.init(init);

    const app = zig_cli.App{
        .command = .{
            .name = "ai-toolbox",
            .description = .{ .one_line = "Install AI skills, MCP configs, and agent souls" },
            .target = .{
                .subcommands = &.{
                    .{
                        .name = "skill",
                        .description = .{ .one_line = "Install a skill to Claude Code and Cursor" },
                        .options = &.{
                            .{
                                .long_name = "local",
                                .short_alias = 'l',
                                .help = "Install from local repository instead of fetching from remote",
                                .value_ref = r.mkRef(&config.local),
                            },
                            .{
                                .long_name = "branch",
                                .short_alias = 'b',
                                .help = "Git branch to fetch from (default: trunk). Ignored with --local",
                                .value_ref = r.mkRef(&config.branch),
                            },
                        },
                        .target = .{
                            .action = .{
                                .positional_args = .{
                                    .optional = &.{.{
                                        .name = "NAME",
                                        .help = "Skill name (e.g. coding/review). Omit to pick interactively.",
                                        .value_ref = r.mkRef(&config.name),
                                    }},
                                },
                                .exec = installSkill,
                            },
                        },
                    },
                    .{
                        .name = "mcp",
                        .description = .{ .one_line = "Install an MCP server config to Claude Code and Cursor" },
                        .options = &.{
                            .{
                                .long_name = "local",
                                .short_alias = 'l',
                                .help = "Install from local repository instead of fetching from remote",
                                .value_ref = r.mkRef(&config.local),
                            },
                            .{
                                .long_name = "branch",
                                .short_alias = 'b',
                                .help = "Git branch to fetch from (default: trunk). Ignored with --local",
                                .value_ref = r.mkRef(&config.branch),
                            },
                        },
                        .target = .{
                            .action = .{
                                .positional_args = .{
                                    .optional = &.{.{
                                        .name = "NAME",
                                        .help = "MCP name (e.g. github). Omit to pick interactively.",
                                        .value_ref = r.mkRef(&config.name),
                                    }},
                                },
                                .exec = installMcp,
                            },
                        },
                    },
                    .{
                        .name = "soul",
                        .description = .{ .one_line = "Install an agent soul to Claude Code and Cursor" },
                        .options = &.{
                            .{
                                .long_name = "local",
                                .short_alias = 'l',
                                .help = "Install from local repository instead of fetching from remote",
                                .value_ref = r.mkRef(&config.local),
                            },
                            .{
                                .long_name = "branch",
                                .short_alias = 'b',
                                .help = "Git branch to fetch from (default: trunk). Ignored with --local",
                                .value_ref = r.mkRef(&config.branch),
                            },
                        },
                        .target = .{
                            .action = .{
                                .positional_args = .{
                                    .optional = &.{.{
                                        .name = "NAME",
                                        .help = "Soul name (e.g. nutritionist). Omit to pick interactively.",
                                        .value_ref = r.mkRef(&config.name),
                                    }},
                                },
                                .exec = installSoul,
                            },
                        },
                    },
                },
            },
        },
        .version = "0.1.0",
    };

    return r.run(&app);
}

fn getOptions() installer.Options {
    const branch = if (config.branch.len > 0) config.branch else "trunk";
    if (config.local and config.branch.len > 0) {
        installer.logWarning("--branch is ignored in local mode");
    }
    return .{
        .local = config.local,
        .branch = branch,
    };
}

fn installSkill() !void {
    try installer.installSkill(config.name, getOptions());
}

fn installMcp() !void {
    try installer.installMcp(config.name, getOptions());
}

fn installSoul() !void {
    try installer.installSoul(config.name, getOptions());
}
