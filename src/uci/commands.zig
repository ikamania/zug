const std = @import("std");

const Board = @import("../board/board.zig").Board;
const fen = @import("../board/fen.zig");

const Fen = fen.Fen;
const fromFen = fen.fromFen;

pub const Command = enum {
    quit,
    uci,
    ucinewgame,
    setoption,
    position,
    go,
    stop,
    ponderhit,
};

pub fn uci(stdout: anytype) !void {
    try stdout.print("id name Zug\n", .{});
    try stdout.print("id author Irakli Mania\n", .{});
    try stdout.print("uciok\n", .{});
}

pub fn ucinewgame(board: *Board) void {
    board.reset();
}

pub fn setoption() void {}

pub fn position(board: *Board, tokens: *std.mem.TokenIterator(u8, .scalar)) !void {
    const position_type = tokens.next() orelse return error.InvalidPosition;

    if (std.mem.eql(u8, position_type, "startpos")) {
        board.reset();
    } else if (std.mem.eql(u8, position_type, "fen")) {
        var x_fen: Fen = .{};

        while (tokens.next()) |token| {
            if (std.mem.eql(u8, token, "moves")) {
                // handle moves
                break;
            }
            if (x_fen.count > 0) x_fen.append(' ');

            try x_fen.appendSlice(token);
        }

        board.* = try fromFen(x_fen.slice());
    } else {
        return error.InvalidPosition;
    }
}

pub fn go() void {}

pub fn stop() void {}

pub fn ponderhit() void {}
