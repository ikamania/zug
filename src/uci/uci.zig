const std = @import("std");

pub fn run(io: std.Io) !void {
    var stdout_writer = std.Io.File.stdout().writer(io, &.{});
    const stdout = &stdout_writer.interface;

    var read_buf: [256]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &read_buf);
    const stdin = &stdin_reader.interface;

    while (true) {
        const raw_line = try stdin.takeDelimiter('\n') orelse break;

        if (raw_line.len == 0) continue;

        if (std.mem.eql(u8, raw_line, "quit")) {
            try stdout.print("you typed: {s}\n", .{raw_line});

            break;
        }
    }
}
