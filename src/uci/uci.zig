const std = @import("std");

pub fn run(io: std.Io) !void {
    var stdout_writer = std.Io.File.stdout().writer(io, &.{});
    const stdout = &stdout_writer.interface;

    var read_buf: [256]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &read_buf);
    const stdin = &stdin_reader.interface;

    while (true) {
        const raw_line = try stdin.takeDelimiter('\n') orelse break;
        const line = std.mem.trim(u8, raw_line, " \n");

        if (line.len == 0) continue;

        var tokens = std.mem.tokenizeScalar(u8, line, ' ');
        const command = tokens.next() orelse continue;

        if (std.mem.eql(u8, command, "uci")) {
            try stdout.print("id name Zug\n", .{});
            try stdout.print("id author Irakli Mania\n", .{});
            try stdout.print("uciok\n", .{});
        } else if (std.mem.eql(u8, command, "quit")) {
            break;
        } else if (std.mem.eql(u8, command, "setoption")) {
            try stdout.print("not implemented\n", .{});
        } else if (std.mem.eql(u8, command, "position")) {
            try stdout.print("not implemented\n", .{});
        } else if (std.mem.eql(u8, command, "ucinewgame")) {
            try stdout.print("not implemented\n", .{});
        } else if (std.mem.eql(u8, command, "isready")) {
            try stdout.print("not implemented\n", .{});
        } else if (std.mem.eql(u8, command, "go")) {
            try stdout.print("not implemented\n", .{});
        } else if (std.mem.eql(u8, command, "stop")) {
            try stdout.print("not implemented\n", .{});
        } else if (std.mem.eql(u8, command, "ponderhit")) {
            try stdout.print("not implemented\n", .{});
        }
    }
}
