const std = @import("std");

const commands = @import("commands.zig");

const Board = @import("../board/board.zig").Board;
const print = @import("../utils/printer.zig");

pub fn run(io: std.Io) !void {
    var board = Board.empty();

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
            try commands.uci(stdout);
        } else if (std.mem.eql(u8, command, "quit")) {
            break;
        } else if (std.mem.eql(u8, command, "setoption")) {
            commands.setoption();
        } else if (std.mem.eql(u8, command, "position")) {
            try commands.position(&board, &tokens);
        } else if (std.mem.eql(u8, command, "ucinewgame")) {
            commands.ucinewgame(&board);
        } else if (std.mem.eql(u8, command, "isready")) {
            try stdout.print("readyok\n", .{});
        } else if (std.mem.eql(u8, command, "go")) {
            commands.go();
        } else if (std.mem.eql(u8, command, "stop")) {
            commands.stop();
        } else if (std.mem.eql(u8, command, "ponderhit")) {
            commands.ponderhit();
        }

        print.printBoard(&board, 0);
    }
}
