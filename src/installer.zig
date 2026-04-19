const std = @import("std");
const Dir = std.Io.Dir;
const File = std.Io.File;
const Io = std.Io;
const mem = std.mem;
const Allocator = mem.Allocator;
const ArrayList = std.ArrayList;
const registry = @import("registry.zig");

const Target = enum { claude_code, cursor };

const target_labels = [_][]const u8{ "Claude Code", "Cursor" };

const repo_owner = "GROOOOAAAARK";
const repo_name = "ai-toolbox";

pub const Options = struct {
    local: bool,
    branch: []const u8,
};

const ResourceKind = enum {
    skills,
    souls,
    mcp,

    fn label(self: ResourceKind) []const u8 {
        return switch (self) {
            .skills => "skills",
            .souls => "souls",
            .mcp => "mcp",
        };
    }

    fn files(self: ResourceKind) []const []const u8 {
        return switch (self) {
            .skills => &.{"SKILL.md"},
            .souls => &.{ "SOUL.md", "IDENTITY.md", "SKILL.md" },
            .mcp => &.{"config.template.json"},
        };
    }

    fn registryItems(self: ResourceKind) []const []const u8 {
        return switch (self) {
            .skills => &registry.skills,
            .souls => &registry.souls,
            .mcp => &registry.mcps,
        };
    }
};

var global_io: Io = undefined;

pub fn setIo(io: Io) void {
    global_io = io;
}

// ── Public entry points ─────────────────────────────────────────────

pub fn installSkill(name_arg: []const u8, opts: Options) !void {
    if (opts.local) {
        try installLocalResource(.skills, name_arg, copyResourceToTargets);
    } else {
        try installRemoteResource(.skills, name_arg, opts.branch, copyRemoteToTargets);
    }
}

pub fn installSoul(name_arg: []const u8, opts: Options) !void {
    if (opts.local) {
        try installLocalResource(.souls, name_arg, copyResourceToTargets);
    } else {
        try installRemoteResource(.souls, name_arg, opts.branch, copyRemoteToTargets);
    }
}

pub fn installMcp(name_arg: []const u8, opts: Options) !void {
    if (opts.local) {
        try installLocalResource(.mcp, name_arg, installMcpConfig);
    } else {
        try installRemoteResource(.mcp, name_arg, opts.branch, installRemoteMcpConfig);
    }
}

pub fn logWarning(comptime msg: []const u8) void {
    write("Warning: " ++ msg ++ "\n", .{}) catch {};
}

// ── Local resource installer ────────────────────────────────────────

fn installLocalResource(
    kind: ResourceKind,
    name_arg: []const u8,
    comptime handler: fn (Allocator, []const u8, []const u8) anyerror!void,
) !void {
    const io = global_io;
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    const toolbox_root = try findToolboxRoot(allocator, io);
    const resource_dir_path = try std.fmt.allocPrint(allocator, "{s}/{s}", .{ toolbox_root, kind.label() });

    var resource_dir = Dir.openDirAbsolute(io, resource_dir_path, .{ .iterate = true }) catch {
        try write("Error: could not open {s} directory at {s}\n", .{ kind.label(), resource_dir_path });
        return;
    };
    defer resource_dir.close(io);

    var items: ArrayList([]const u8) = .empty;
    try listLeafDirs(allocator, io, resource_dir, "", &items);

    if (items.items.len == 0) {
        try write("No {s} found in {s}\n", .{ kind.label(), resource_dir_path });
        return;
    }

    const name = if (name_arg.len == 0)
        try pickInteractive(allocator, items.items, kind.label())
    else
        name_arg;

    try handler(allocator, name, resource_dir_path);
}

// ── Remote resource installer ───────────────────────────────────────

fn installRemoteResource(
    kind: ResourceKind,
    name_arg: []const u8,
    branch: []const u8,
    handler: *const fn (Allocator, []const u8, []const u8, ResourceKind) anyerror!void,
) !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    const items = kind.registryItems();

    const name = if (name_arg.len == 0)
        try pickInteractive(allocator, items, kind.label())
    else
        name_arg;

    try handler(allocator, name, branch, kind);
}

fn fetchRemoteFile(allocator: Allocator, io: Io, branch: []const u8, kind: ResourceKind, name: []const u8, filename: []const u8) ![]const u8 {
    const url = try std.fmt.allocPrint(
        allocator,
        "https://raw.githubusercontent.com/{s}/{s}/{s}/{s}/{s}/{s}",
        .{ repo_owner, repo_name, branch, kind.label(), name, filename },
    );

    var client: std.http.Client = .{ .allocator = allocator, .io = io };
    defer client.deinit();

    var body: ArrayList(u8) = .empty;
    var aw: Io.Writer.Allocating = .fromArrayList(allocator, &body);

    const result = client.fetch(.{
        .location = .{ .url = url },
        .response_writer = &aw.writer,
    }) catch {
        try write("  Error: network request failed for {s}\n", .{filename});
        return error.FetchFailed;
    };

    body = aw.toArrayList();

    if (result.status != .ok) {
        try write("  Error: could not fetch {s} (HTTP {d})\n", .{ filename, @intFromEnum(result.status) });
        return error.FetchFailed;
    }

    return body.items;
}

fn copyRemoteToTargets(allocator: Allocator, name: []const u8, branch: []const u8, kind: ResourceKind) !void {
    const io = global_io;

    try write("\nFetching {s} from {s}/{s} ({s})...\n", .{ name, repo_owner, repo_name, branch });

    const tmp_base = getenv("TMPDIR") orelse "/tmp";
    const tmp_dir = try std.fmt.allocPrint(allocator, "{s}/ai-toolbox-{s}", .{ tmp_base, name });
    try ensureDirPath(allocator, io, tmp_dir);

    const filenames = kind.files();
    for (filenames) |filename| {
        const content = fetchRemoteFile(allocator, io, branch, kind, name, filename) catch |err| switch (err) {
            error.FetchFailed => return,
            else => return err,
        };
        const file_path = try std.fmt.allocPrint(allocator, "{s}/{s}", .{ tmp_dir, filename });
        const file = try Dir.createFileAbsolute(io, file_path, .{});
        defer file.close(io);
        try file.writeStreamingAll(io, content);
        try write("  Downloaded {s}\n", .{filename});
    }

    const targets = try selectTargets(allocator);
    for (targets) |target| {
        const dest_path = try getResourceInstallPath(allocator, target, name);
        copyDir(allocator, io, tmp_dir, dest_path) catch |err| {
            try write("  Warning: failed to copy to {s}: {}\n", .{ dest_path, err });
            continue;
        };
        try write("  Installed to {s} ({s})\n", .{ target_labels[@intFromEnum(target)], dest_path });
    }
}

fn installRemoteMcpConfig(allocator: Allocator, name: []const u8, branch: []const u8, kind: ResourceKind) !void {
    const io = global_io;

    try write("\nFetching {s} from {s}/{s} ({s})...\n", .{ name, repo_owner, repo_name, branch });

    const template = fetchRemoteFile(allocator, io, branch, kind, name, "config.template.json") catch |err| switch (err) {
        error.FetchFailed => return,
        else => return err,
    };
    try write("  Downloaded config.template.json\n", .{});

    var placeholders: ArrayList([]const u8) = .empty;
    try extractPlaceholders(allocator, template, &placeholders);

    var replacements = std.StringHashMap([]const u8).init(allocator);

    if (placeholders.items.len > 0) {
        try write("\nConfigure {s} MCP — fill in the required values:\n", .{name});
        try write("(press Enter to keep placeholder as-is)\n\n", .{});

        for (placeholders.items) |placeholder| {
            try write("  {s}: ", .{placeholder});
            const value = try readLine(allocator);
            if (value.len > 0) {
                const key = try std.fmt.allocPrint(allocator, "{{{{{s}}}}}", .{placeholder});
                try replacements.put(key, value);
            }
        }
    }

    var filled = try allocator.dupe(u8, template);

    var rit = replacements.iterator();
    while (rit.next()) |entry| {
        const new = try mem.replaceOwned(u8, allocator, filled, entry.key_ptr.*, entry.value_ptr.*);
        filled = new;
    }

    const targets = try selectTargets(allocator);

    for (targets) |target| {
        mergeMcpIntoConfig(allocator, io, target, filled, name) catch |err| {
            try write("  Warning: failed to install to {s}: {}\n", .{ target_labels[@intFromEnum(target)], err });
        };
    }
}

// ── MCP install (local) ─────────────────────────────────────────────

fn installMcpConfig(allocator: Allocator, name: []const u8, resource_dir_path: []const u8) !void {
    const io = global_io;
    const template_path = try std.fmt.allocPrint(allocator, "{s}/{s}/config.template.json", .{ resource_dir_path, name });

    const template = Dir.cwd().readFileAlloc(io, template_path, allocator, .unlimited) catch {
        try write("Error: could not read template at {s}\n", .{template_path});
        return;
    };

    var placeholders: ArrayList([]const u8) = .empty;
    try extractPlaceholders(allocator, template, &placeholders);

    var replacements = std.StringHashMap([]const u8).init(allocator);

    if (placeholders.items.len > 0) {
        try write("\nConfigure {s} MCP — fill in the required values:\n", .{name});
        try write("(press Enter to keep placeholder as-is)\n\n", .{});

        for (placeholders.items) |placeholder| {
            try write("  {s}: ", .{placeholder});
            const value = try readLine(allocator);
            if (value.len > 0) {
                const key = try std.fmt.allocPrint(allocator, "{{{{{s}}}}}", .{placeholder});
                try replacements.put(key, value);
            }
        }
    }

    var filled = try allocator.dupe(u8, template);

    var rit = replacements.iterator();
    while (rit.next()) |entry| {
        const new = try mem.replaceOwned(u8, allocator, filled, entry.key_ptr.*, entry.value_ptr.*);
        filled = new;
    }

    const targets = try selectTargets(allocator);

    for (targets) |target| {
        mergeMcpIntoConfig(allocator, io, target, filled, name) catch |err| {
            try write("  Warning: failed to install to {s}: {}\n", .{ target_labels[@intFromEnum(target)], err });
        };
    }
}

fn mergeMcpIntoConfig(allocator: Allocator, io: Io, target: Target, filled_template: []const u8, name: []const u8) !void {
    const config_path = try getMcpConfigPath(allocator, target);

    try ensureParentDir(allocator, io, config_path);

    const existing = Dir.cwd().readFileAlloc(io, config_path, allocator, .unlimited) catch null;

    const new_server_block = extractMcpServerBlock(filled_template) orelse {
        try write("  Error: template has no mcpServers block\n", .{});
        return;
    };

    var result: ArrayList(u8) = .empty;

    if (existing) |content| {
        if (mem.indexOf(u8, content, "\"mcpServers\"")) |servers_pos| {
            if (mem.indexOfPos(u8, content, servers_pos, "{")) |brace_start| {
                const insert_pos = brace_start + 1;
                try result.appendSlice(allocator, content[0..insert_pos]);
                try result.appendSlice(allocator, "\n    ");
                try result.appendSlice(allocator, new_server_block);
                try result.appendSlice(allocator, ",");
                try result.appendSlice(allocator, content[insert_pos..]);
            } else {
                try result.appendSlice(allocator, filled_template);
            }
        } else {
            if (mem.lastIndexOf(u8, content, "}")) |last_brace| {
                try result.appendSlice(allocator, content[0..last_brace]);
                const before = mem.trim(u8, content[0..last_brace], " \n\r\t");
                if (before.len > 1) {
                    try result.appendSlice(allocator, ",\n");
                }
                try result.appendSlice(allocator, "  \"mcpServers\": {\n    ");
                try result.appendSlice(allocator, new_server_block);
                try result.appendSlice(allocator, "\n  }\n}");
            } else {
                try result.appendSlice(allocator, filled_template);
            }
        }
    } else {
        try result.appendSlice(allocator, filled_template);
    }

    const file = try Dir.createFileAbsolute(io, config_path, .{});
    defer file.close(io);
    try file.writeStreamingAll(io, result.items);

    try write("  Installed {s} MCP to {s} ({s})\n", .{ name, target_labels[@intFromEnum(target)], config_path });
}

fn extractMcpServerBlock(template: []const u8) ?[]const u8 {
    const marker = "\"mcpServers\"";
    const servers_pos = mem.indexOf(u8, template, marker) orelse return null;
    const after_marker = servers_pos + marker.len;

    var depth: isize = 0;
    var outer_brace_start: ?usize = null;
    var outer_brace_end: ?usize = null;

    for (template[after_marker..], 0..) |c, i| {
        const abs_i = after_marker + i;
        if (c == '{') {
            depth += 1;
            if (depth == 1) outer_brace_start = abs_i;
        } else if (c == '}') {
            depth -= 1;
            if (depth == 0 and outer_brace_start != null) {
                outer_brace_end = abs_i;
                break;
            }
        }
    }

    const brace_start = outer_brace_start orelse return null;
    const brace_end = outer_brace_end orelse return null;

    const inner = template[brace_start + 1 .. brace_end];
    return mem.trim(u8, inner, " \n\r\t");
}

// ── Skill / Soul copy (local) ───────────────────────────────────────

fn copyResourceToTargets(allocator: Allocator, name: []const u8, resource_dir_path: []const u8) !void {
    const io = global_io;
    const src_path = try std.fmt.allocPrint(allocator, "{s}/{s}", .{ resource_dir_path, name });

    _ = Dir.openDirAbsolute(io, src_path, .{ .iterate = true }) catch {
        try write("Error: could not open {s}\n", .{src_path});
        return;
    };

    const targets = try selectTargets(allocator);

    for (targets) |target| {
        const dest_path = try getResourceInstallPath(allocator, target, name);

        copyDir(allocator, io, src_path, dest_path) catch |err| {
            try write("  Warning: failed to copy to {s}: {}\n", .{ dest_path, err });
            continue;
        };
        try write("  Installed to {s} ({s})\n", .{ target_labels[@intFromEnum(target)], dest_path });
    }
}

fn copyDir(allocator: Allocator, io: Io, src_path: []const u8, dest_path: []const u8) !void {
    try ensureDirPath(allocator, io, dest_path);

    var src_dir = try Dir.openDirAbsolute(io, src_path, .{ .iterate = true });
    defer src_dir.close(io);

    var iter = src_dir.iterate();
    while (try iter.next(io)) |entry| {
        if (mem.startsWith(u8, entry.name, ".")) continue;
        if (mem.eql(u8, entry.name, "README.md")) continue;

        const child_src = try std.fmt.allocPrint(allocator, "{s}/{s}", .{ src_path, entry.name });
        const child_dest = try std.fmt.allocPrint(allocator, "{s}/{s}", .{ dest_path, entry.name });

        switch (entry.kind) {
            .directory => try copyDir(allocator, io, child_src, child_dest),
            .file => try copyFile(io, child_src, child_dest),
            else => {},
        }
    }
}

fn copyFile(io: Io, src_path: []const u8, dest_path: []const u8) !void {
    const src = try Dir.openFileAbsolute(io, src_path, .{});
    defer src.close(io);

    const dest = try Dir.createFileAbsolute(io, dest_path, .{});
    defer dest.close(io);

    var read_buf: [8192]u8 = undefined;
    var reader = src.reader(io, &read_buf);
    var write_buf: [8192]u8 = undefined;
    var writer_obj = dest.writer(io, &write_buf);

    _ = try reader.interface.streamRemaining(&writer_obj.interface);
    try writer_obj.interface.flush();
}

// ── Target selection ────────────────────────────────────────────────

fn selectTargets(allocator: Allocator) ![]Target {
    try write("\nInstall to:\n", .{});
    try write("  [1] Claude Code\n", .{});
    try write("  [2] Cursor\n", .{});
    try write("  [3] Both\n", .{});
    try write("\nChoice [3]: ", .{});

    const line = try readLine(allocator);
    const trimmed = mem.trim(u8, line, " \t\r\n");

    var count: usize = 2;
    var t0: Target = .claude_code;
    const t1: Target = .cursor;

    if (trimmed.len == 0 or mem.eql(u8, trimmed, "3")) {
        // default: both
    } else if (mem.eql(u8, trimmed, "1")) {
        count = 1;
        t0 = .claude_code;
    } else if (mem.eql(u8, trimmed, "2")) {
        count = 1;
        t0 = .cursor;
    } else {
        try write("Invalid choice, defaulting to both.\n", .{});
    }

    const targets = try allocator.alloc(Target, count);
    targets[0] = t0;
    if (count > 1) targets[1] = t1;
    return targets;
}

fn getMcpConfigPath(allocator: Allocator, target: Target) ![]const u8 {
    const home = getenv("HOME") orelse return error.NoHome;
    return switch (target) {
        .claude_code => try std.fmt.allocPrint(allocator, "{s}/.claude.json", .{home}),
        .cursor => try std.fmt.allocPrint(allocator, "{s}/.cursor/mcp.json", .{home}),
    };
}

fn getResourceInstallPath(allocator: Allocator, target: Target, name: []const u8) ![]const u8 {
    const home = getenv("HOME") orelse return error.NoHome;
    const basename = if (mem.lastIndexOf(u8, name, "/")) |i| name[i + 1 ..] else name;
    return switch (target) {
        .claude_code => try std.fmt.allocPrint(allocator, "{s}/.claude/commands/{s}", .{ home, basename }),
        .cursor => try std.fmt.allocPrint(allocator, "{s}/.cursor/skills-cursor/{s}", .{ home, basename }),
    };
}

// ── Helpers ─────────────────────────────────────────────────────────

fn getenv(name: [*:0]const u8) ?[]const u8 {
    const val = std.c.getenv(name) orelse return null;
    return mem.sliceTo(val, 0);
}

fn findToolboxRoot(allocator: Allocator, io: Io) ![]const u8 {
    if (getenv("AI_TOOLBOX_ROOT")) |root| {
        return allocator.dupe(u8, root);
    }

    const self_path = std.process.executablePathAlloc(io, allocator) catch null;
    if (self_path) |path| {
        var dir_path = try allocator.dupe(u8, path);
        while (true) {
            const parent = std.fs.path.dirname(dir_path) orelse break;
            dir_path = try allocator.dupe(u8, parent);

            const check = try std.fmt.allocPrint(allocator, "{s}/mcp", .{dir_path});
            var d = Dir.openDirAbsolute(io, check, .{}) catch continue;
            d.close(io);
            return dir_path;
        }
    }

    const cwd_path = std.process.currentPathAlloc(io, allocator) catch {
        try write("Error: could not determine current directory\n", .{});
        std.process.exit(1);
    };

    const check = try std.fmt.allocPrint(allocator, "{s}/mcp", .{cwd_path});
    var cwd_check = Dir.openDirAbsolute(io, check, .{}) catch {
        try write("Error: could not find ai-toolbox root. Set AI_TOOLBOX_ROOT or run from the repo.\n", .{});
        std.process.exit(1);
    };
    cwd_check.close(io);
    return cwd_path;
}

fn listLeafDirs(allocator: Allocator, io: Io, dir: Dir, prefix: []const u8, items: *ArrayList([]const u8)) !void {
    var iter = dir.iterate();
    while (try iter.next(io)) |entry| {
        if (entry.kind != .directory) continue;
        if (mem.startsWith(u8, entry.name, ".")) continue;

        const full_name = if (prefix.len > 0)
            try std.fmt.allocPrint(allocator, "{s}/{s}", .{ prefix, entry.name })
        else
            try allocator.dupe(u8, entry.name);

        var sub_dir = dir.openDir(io, entry.name, .{ .iterate = true }) catch {
            continue;
        };
        defer sub_dir.close(io);

        var has_subdirs = false;
        var sub_iter = sub_dir.iterate();
        while (try sub_iter.next(io)) |sub_entry| {
            if (sub_entry.kind == .directory and !mem.startsWith(u8, sub_entry.name, ".")) {
                has_subdirs = true;
                break;
            }
        }

        if (has_subdirs) {
            var reopened = dir.openDir(io, entry.name, .{ .iterate = true }) catch continue;
            defer reopened.close(io);
            try listLeafDirs(allocator, io, reopened, full_name, items);
        } else {
            try items.append(allocator, full_name);
        }
    }
}

fn pickInteractive(allocator: Allocator, items: []const []const u8, kind: []const u8) ![]const u8 {
    try write("\nAvailable {s}:\n", .{kind});
    for (items, 0..) |item, i| {
        try write("  [{d}] {s}\n", .{ i + 1, item });
    }
    try write("\nChoice: ", .{});

    const line = try readLine(allocator);
    const trimmed = mem.trim(u8, line, " \t\r\n");
    const choice = std.fmt.parseInt(usize, trimmed, 10) catch {
        try write("Invalid choice.\n", .{});
        std.process.exit(1);
    };

    if (choice < 1 or choice > items.len) {
        try write("Choice out of range.\n", .{});
        std.process.exit(1);
    }

    return items[choice - 1];
}

fn extractPlaceholders(allocator: Allocator, template: []const u8, out: *ArrayList([]const u8)) !void {
    var seen = std.StringHashMap(void).init(allocator);
    defer seen.deinit();

    var i: usize = 0;
    while (i + 3 < template.len) {
        if (template[i] == '{' and template[i + 1] == '{') {
            const start = i + 2;
            if (mem.indexOfPos(u8, template, start, "}}")) |end| {
                const key = template[start..end];
                if (!seen.contains(key)) {
                    const duped = try allocator.dupe(u8, key);
                    try out.append(allocator, duped);
                    try seen.put(duped, {});
                }
                i = end + 2;
                continue;
            }
        }
        i += 1;
    }
}

fn readLine(allocator: Allocator) ![]const u8 {
    var buf: [4096]u8 = undefined;
    var pos: usize = 0;

    while (pos < buf.len) {
        const ret = std.c.read(0, @ptrCast(&buf[pos]), 1);
        if (ret <= 0) break;
        if (buf[pos] == '\n') break;
        pos += 1;
    }

    return allocator.dupe(u8, buf[0..pos]);
}

fn write(comptime fmt: []const u8, args: anytype) !void {
    var buf: [4096]u8 = undefined;
    const msg = std.fmt.bufPrint(&buf, fmt, args) catch return;
    _ = std.c.write(2, @ptrCast(msg.ptr), msg.len);
}

fn ensureDirPath(allocator: Allocator, io: Io, path: []const u8) !void {
    var ancestors: ArrayList([]const u8) = .empty;
    var current = path;
    while (true) {
        var dir = Dir.openDirAbsolute(io, current, .{}) catch {
            try ancestors.append(allocator, current);
            current = std.fs.path.dirname(current) orelse break;
            continue;
        };
        dir.close(io);
        break;
    }
    var i = ancestors.items.len;
    while (i > 0) {
        i -= 1;
        Dir.createDirAbsolute(io, ancestors.items[i], .default_dir) catch |err| switch (err) {
            error.PathAlreadyExists => {},
            else => return err,
        };
    }
}

fn ensureParentDir(allocator: Allocator, io: Io, path: []const u8) !void {
    const parent = std.fs.path.dirname(path) orelse return;
    try ensureDirPath(allocator, io, parent);
}
