const std = @import("std");

const Board = @import("../board/board.zig").Board;
const Piece = @import("../board/piece.zig").Piece;

pub fn printBoard(board: *const Board, attacking: u64) void {
    for (0..8) |r| {
        const rank = 7 - r;
        for (0..8) |f| {
            const file = 7 - f;
            const square: u6 = @intCast(rank * 8 + file);
            const mask = @as(u64, 1) << square;

            var found = false;
            for (board.pieces, 0..) |color, j| {
                for (color, 0..) |piece, i| {
                    if ((attacking & mask) != 0) {
                        std.debug.print("A ", .{});

                        found = true;
                        break;
                    }

                    if ((piece & mask) != 0) {
                        const symbol = pieceSymbol(@fromBackingInt(@intCast(i)));

                        const final_symbol = if (j == 0)
                            symbol
                        else
                            std.ascii.toLower(symbol);

                        std.debug.print("{c} ", .{final_symbol});

                        found = true;
                        break;
                    }
                }
                if (found) break;
            }
            if (!found) std.debug.print("X ", .{});
        }
        std.debug.print("\n", .{});
    }
}

fn pieceSymbol(piece: Piece) u8 {
    return switch (piece) {
        .pawn => 'P',
        .knight => 'N',
        .bishop => 'B',
        .rook => 'R',
        .queen => 'Q',
        .king => 'K',
    };
}
