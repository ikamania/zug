const std = @import("std");

const Command = @import("commands.zig").Command;
const Commands = @import("commands.zig").Commands;

const Board = @import("../board/board.zig").Board;
const SearchManager = @import("../search/search_manager.zig").SearchManager;

pub fn run(io: std.Io) !void {
    var stdout_writer = std.Io.File.stdout().writer(io, &.{});
    const stdout = &stdout_writer.interface;

    var read_buf: [256]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &read_buf);
    const stdin = &stdin_reader.interface;

    var commands = Commands.init(stdout);

    while (true) {
        const raw_line = try stdin.takeDelimiter('\n') orelse break;
        const line = std.mem.trim(u8, raw_line, " \n");

        if (line.len == 0) continue;

        var tokens = std.mem.tokenizeScalar(u8, line, ' ');

        const command = std.meta.stringToEnum(Command, tokens.next() orelse continue) orelse continue;

        switch (command) {
            .quit => {
                commands.quit();
                break;
            },
            .uci => {
                try commands.uci();
            },
            .isready => {
                // check if position is loaded
                try stdout.print("readyok\n", .{});
            },
            .ucinewgame => {
                commands.ucinewgame();
            },
            .setoption => {
                commands.setoption();
            },
            .position => {
                try commands.position(&tokens);
            },
            .go => {
                try commands.go(&tokens);
            },
            .stop => {
                commands.stop();
            },
            .ponderhit => {
                commands.ponderhit();
            },
        }
    }
}
