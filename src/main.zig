const std = @import("std");
const cli = @import("cli.zig");
const welcome = @import("welcome.zig");

pub fn main(init: std.process.Init) !void {
    var args_it = try std.process.Args.Iterator.initAllocator(init.minimal.args, init.gpa);
    defer args_it.deinit();

    _ = args_it.next(); // executable name
    if (args_it.next() == null) {
        try welcome.print(init.io);
        return;
    }

    return cli.run(&init);
}
