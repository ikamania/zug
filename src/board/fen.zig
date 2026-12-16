const std = @import("std");
const Board = @import("board.zig").Board;
const PieceInfo = @import("board.zig").PieceInfo;

pub fn fromFen(fen: []const u8) !Board {
    var board = Board.empty();
    var parts = std.mem.tokenizeScalar(u8, fen, ' ');

    const placement = parts.next() orelse return error.InvalidPiecePlacement;

    var rank: usize = 7;
    var file: usize = 0;

    for (placement) |c| {
        if (c == '/') {
            if (file != 8) return error.InvalidFileCount;
            if (rank == 0) return error.InvalidRankCount;

            rank -= 1;
            file = 0;

            continue;
        }

        if (c >= '1' and c <= '8') {
            file += c - '0';

            if (file > 8) return error.InvalidFileCount;
            continue;
        }

        if (file >= 8) return error.InvalidFileCount;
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

            else => return error.InvalidPieceChar,
        };
        board.pieces[@backingInt(piece.color)][@backingInt(piece.piece)] |= mask;

        file += 1;
    }
    if (rank != 0) return error.InvalidRankCount;
    if (file != 8) return error.InvalidFileCount;

    const active_color = parts.next() orelse return error.MissingField;

    if (active_color.len != 1) return error.InvalidActiveColor;

    board.side_to_move = switch (active_color[0]) {
        'w' => .white,
        'b' => .black,
        else => return error.InvalidActiveColor,
    };

    const castling = parts.next() orelse return error.MissingField;
    if (castling[0] != '-') {
        for (castling) |c| {
            switch (c) {
                'K' => board.castling.white_king_side = true,
                'Q' => board.castling.white_queen_side = true,
                'k' => board.castling.black_king_side = true,
                'q' => board.castling.black_queen_side = true,
                else => return error.InvalidCastlingRights,
            }
        }
    }

    const en_passant = parts.next() orelse return error.MissingField;
    if (en_passant.len == 1 and en_passant[0] == '-') {
        board.en_passant = null;
    } else {
        if (en_passant.len != 2) return error.InvalidEnPassant;

        if (en_passant[0] < 'a' or en_passant[0] > 'h') return error.InvalidEnPassant;
        if (en_passant[1] != '3' and en_passant[1] != '6') return error.InvalidEnPassant;

        const f_ep: u6 = @intCast(en_passant[0] - 'a');
        const r_ep: u6 = @intCast(en_passant[1] - '1');

        board.en_passant = r_ep * 8 + f_ep;
    }

    const halfmove = parts.next() orelse return error.MissingField;
    board.halfmove_clock = std.fmt.parseInt(
        u16,
        halfmove,
        10,
    ) catch return error.InvalidHalfmoveClock;

    const fullmove = parts.next() orelse return error.MissingField;
    board.fullmove_clock = std.fmt.parseInt(
        u16,
        fullmove,
        10,
    ) catch return error.InvalidFullmoveClock;

    if (board.fullmove_clock == 0) return error.InvalidFullmoveClock;

    return board;
}

// pub fn toFen(board: *const Board) []const u8 {
//     return "fen";
// }
