const Board = @import("../board/board.zig").Board;
const Color = @import("../board/color.zig").Color;
const Piece = @import("../board/piece.zig").Piece;

const Move = @import("move.zig").Move;
const MoveList = @import("move_list.zig").MoveList;

const FILE_A: u64 = 0x0101010101010101;
const FILE_H: u64 = 0x8080808080808080;

const RANK_3: u64 = 0x0000000000FF0000;
const RANK_2: u64 = 0x000000000000FF00;
const RANK_6: u64 = 0x0000FF0000000000;
const RANK_7: u64 = 0x00FF000000000000;
const RANK_1: u64 = 0x00000000000000FF;

const PROMOTIONS: [4]Piece = .{ .rook, .bishop, .queen, .knight };

fn opposite(color: Color) Color {
    return if (color == .white) return .black else .white;
}

fn getOccupancy(board: *const Board, color: Color) u64 {
    var occupancy: u64 = 0;

    for (board.pieces[@backingInt(color)]) |piece| {
        occupancy |= piece;
    }
    return occupancy;
}

fn getAllOccupancy(board: *Board) u64 {
    return getOccupancy(board, .white) | getOccupancy(board, .black);
}

pub fn generateMoves(board: *const Board, color: Color) MoveList {
    var moves = MoveList{};

    pawnMoves(board, color, &moves);
    kingMoves(board, color, &moves);

    return moves;
}

fn pawnMoves(board: *const Board, color: Color, moves: *MoveList) void {
    const pawns = board.pieces[@backingInt(color)][@backingInt(Piece.pawn)];

    const enemy = getOccupancy(board, opposite(color));
    const occup = getOccupancy(board, color) | enemy;
    const empty = ~occup;

    var single: u64 = undefined;
    var double: u64 = undefined;
    var left: u64 = undefined;
    var right: u64 = undefined;

    var offsets: [4]i32 = undefined;

    if (color == .white) {
        single = (pawns << 8) & empty;
        double = ((single & RANK_3) << 8) & empty;

        left = ((pawns & ~FILE_A) << 7) & enemy;
        right = ((pawns & ~FILE_H) << 9) & enemy;

        offsets = .{ -8, -16, -7, -9 };
    } else {
        single = (pawns >> 8) & empty;
        double = ((single & RANK_6) >> 8) & empty;

        left = ((pawns & ~FILE_A) >> 9) & enemy;
        right = ((pawns & ~FILE_H) >> 7) & enemy;

        offsets = .{ 8, 16, 9, 7 };
    }

    const targets = [4]u64{ single, double, left, right };

    for (targets, offsets) |target, offset| {
        var bb = target;

        while (bb != 0) {
            const to: u6 = @intCast(@ctz(bb));
            bb &= bb - 1; // kernighan's algorithm

            const from: u6 = @intCast(@as(i32, to) + offset);

            if ((color == .white and to > 55) or (color == .black and to < 9)) {
                for (PROMOTIONS) |promotion| {
                    moves.append(.{
                        .from = from,
                        .to = to,
                        .promotion = promotion,
                    });
                }
            } else {
                moves.append(.{
                    .from = from,
                    .to = to,
                });
            }
        }
    }
}

fn kingMoves(board: *const Board, color: Color, moves: *MoveList) void {
    // this assumes there is only one king on each color
    const kings = board.pieces[@backingInt(color)][@backingInt(Piece.king)];

    if (kings == 0)
        return;

    const occup = ~getOccupancy(board, color);

    var all =
        (kings << 8) |
        (kings >> 8) |
        ((kings & ~FILE_A) << 7) |
        ((kings & ~FILE_A) >> 1) |
        ((kings & ~FILE_A) >> 9) |
        ((kings & ~FILE_H) << 9) |
        ((kings & ~FILE_H) << 1) |
        ((kings & ~FILE_H) >> 7);

    all &= occup;

    const from: u6 = @intCast(@ctz(kings));
    while (all != 0) {
        const to: u6 = @intCast(@ctz(all));
        all &= all - 1;

        moves.append(.{
            .from = from,
            .to = to,
        });
    }
}
