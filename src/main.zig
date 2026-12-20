const std = @import("std");

const uci = @import("uci/uci.zig");

pub fn main(init: std.process.Init) !void {
    try uci.run(init.io);
}
