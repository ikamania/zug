const std = @import("std");

const Board = @import("../board/board.zig").Board;
const Piece = @import("../board/piece.zig").Piece;
const Move = @import("../moves/move.zig").Move;
const fen = @import("../board/fen.zig");

const Fen = fen.Fen;
const fromFen = fen.fromFen;

const search = @import("../search/search.zig");

const squareToInt = @import("../moves/move.zig").squareToInt;

const START_FEN = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1";

pub const Command = enum {
    quit,
    uci,
    isready,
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

pub fn setoption() void {} // configure hash size, threads, search settings, etc

pub fn position(board: *Board, tokens: *std.mem.TokenIterator(u8, .scalar)) !void {
    const position_type = tokens.next() orelse return;
    var moves_consumed = false;

    if (std.mem.eql(u8, position_type, "startpos")) {
        board.* = try fromFen(START_FEN);
    } else if (std.mem.eql(u8, position_type, "fen")) {
        var x_fen: Fen = .{};

        while (tokens.next()) |token| {
            if (std.mem.eql(u8, token, "moves")) {
                moves_consumed = true;
                break;
            }

            if (x_fen.count > 0) x_fen.append(' ');
            try x_fen.appendSlice(token);
        }

        board.* = try fromFen(x_fen.slice());
    } else {
        return;
    }

    if (!moves_consumed) {
        const moves_keyword = tokens.next() orelse return;

        if (!std.mem.eql(u8, moves_keyword, "moves")) return;
    }

    while (tokens.next()) |token| {
        if (token.len < 4) return;

        const from = try squareToInt(token[0..2]);
        const to = try squareToInt(token[2..4]);

        const promotion: ?Piece = if (token.len == 5)
            switch (token[4]) {
                'q' => .queen,
                'r' => .rook,
                'b' => .bishop,
                'n' => .knight,
                else => return,
            }
        else
            null;

        _ = board.makeMove(.{
            .from = from,
            .to = to,
            .promotion = promotion,
        });
    }
}

pub fn go(stdout: anytype, board: *Board, tokens: *std.mem.TokenIterator(u8, .scalar)) !void {
    const go_type = tokens.next() orelse return;

    if (std.mem.eql(u8, go_type, "depth")) {
        const depth_str = tokens.next() orelse return;

        const depth = try std.fmt.parseInt(u8, depth_str, 10);

        if (depth == 0) return;

        const result = search.searchPosition(board, depth);

        try stdout.print("info depth {d} score cp {d}\n", .{ result.depth, result.score });
        try stdout.print("bestmove {s}\n", .{result.best_move.toUci()});
    }
}

pub fn stop() void {}

pub fn ponderhit() void {} // handle pondering (thinking during the opponent's turn)
