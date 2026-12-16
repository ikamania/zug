const std = @import("std");
const Board = @import("board.zig").Board;
const PieceInfo = @import("board.zig").PieceInfo;

pub fn fromFen(fen: []const u8) !Board {
    var board = Board.empty();
    var parts = std.mem.tokenizeScalar(u8, fen, ' ');

    const placement = parts.next() orelse return error.NotValidFen;

    var rank: usize = 7;
    var file: usize = 0;

    for (placement) |c| {
        if (c == '/') {
            if (file != 8 or rank == 0) return error.NotValidFen;

            rank -= 1;
            file = 0;

            continue;
        }

        if (c >= '1' and c <= '8') {
            file += c - '0';

            if (file > 8) return error.NotValidFen;
            continue;
        }

        const squa = rank * 8 + file;
        const mask = @as(u64, 1) << @intCast(squa);

        const piece: PieceInfo = switch (c) {
            'P' => .{ .color = .white, .piece = .pawn },
            'R' => .{ .color = .white, .piece = .rook },
            'K' => .{ .color = .white, .piece = .king },
            'Q' => .{ .color = .white, .piece = .queen },
            'N' => .{ .color = .white, .piece = .knight },
            'B' => .{ .color = .white, .piece = .bishop },

            'p' => .{ .color = .black, .piece = .pawn },
            'r' => .{ .color = .black, .piece = .rook },
            'k' => .{ .color = .black, .piece = .king },
            'q' => .{ .color = .black, .piece = .queen },
            'n' => .{ .color = .black, .piece = .knight },
            'b' => .{ .color = .black, .piece = .bishop },

            else => return error.NotValidFen,
        };
        board.pieces[@backingInt(piece.color)][@backingInt(piece.piece)] |= mask;

        file += 1;
    }
    if (rank != 0 or file != 8) return error.NotValidFen;

    return board;
}

// pub fn toFen(board: *const Board) []const u8 {
//     return "fen";
// }
