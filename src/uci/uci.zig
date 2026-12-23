const std = @import("std");

const Command = @import("commands.zig").Command;
const commands = @import("commands.zig");

const Board = @import("../board/board.zig").Board;
const SearchManager = @import("../search/search_manager.zig").SearchManager;

pub fn run(io: std.Io) !void {
    var board = Board.empty();
    var search_manager = SearchManager{};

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

        const command = std.meta.stringToEnum(Command, tokens.next() orelse continue) orelse continue;

        switch (command) {
            .quit => {
                search_manager.stop();
                search_manager.join();
                break;
            },
            .uci => try commands.uci(stdout),
            .isready => try stdout.print("readyok\n", .{}),
            .ucinewgame => {
                search_manager.stop();
                search_manager.join();

                commands.ucinewgame(&board);
            },
            .setoption => commands.setoption(),
            .position => {
                search_manager.stop();
                search_manager.join();

                try commands.position(&board, &tokens);
            },
            .go => try commands.go(
                &board,
                &tokens,
                &search_manager,
            ),
            .stop => {
                search_manager.stop();
                search_manager.join();
            },
            .ponderhit => commands.ponderhit(),
        }
    }
}
