const Board = @import("../board/board.zig").Board;
const Color = @import("../board/color.zig").Color;
const Piece = @import("../board/piece.zig").Piece;

const Move = @import("move.zig").Move;
const MoveList = @import("move_list.zig").MoveList;

const legal_moves = @import("legal_moves.zig");

const FILE_A: u64 = 0x0101010101010101;
const FILE_B: u64 = 0x0202020202020202;
const FILE_G: u64 = 0x4040404040404040;
const FILE_H: u64 = 0x8080808080808080;

const RANK_3: u64 = 0x0000000000FF0000;
const RANK_6: u64 = 0x0000FF0000000000;
const RANK_7: u64 = 0x00FF000000000000;

const PROMOTIONS: [4]Piece = .{ .rook, .bishop, .queen, .knight };

const ROOK_DIRECTIONS = [_][2]i8{ .{ 0, 1 }, .{ 0, -1 }, .{ 1, 0 }, .{ -1, 0 } };
const BISHOP_DIRECTIONS = [_][2]i8{ .{ 1, 1 }, .{ 1, -1 }, .{ -1, 1 }, .{ -1, -1 } };
const QUEEN_DIRECTIONS = ROOK_DIRECTIONS ++ BISHOP_DIRECTIONS;

const ONE: u64 = 1;

fn opposite(color: Color) Color {
    return if (color == .white) .black else .white;
}

fn getOccupancy(board: *const Board, color: Color) u64 {
    var occupancy: u64 = 0;

    for (board.pieces[@backingInt(color)]) |piece| {
        occupancy |= piece;
    }
    return occupancy;
}

fn getAllOccupancy(board: *const Board) u64 {
    return getOccupancy(board, .white) | getOccupancy(board, .black);
}

fn isSquareAttacked(attacks: u64, square: u6) bool {
    return (attacks & (ONE << square)) != 0;
}

pub fn generateMoves(board: *Board, color: Color) MoveList {
    var moves = MoveList{};

    pawnMoves(board, color, &moves);
    kingMoves(board, color, &moves);
    knightMoves(board, color, &moves);
    rookMoves(board, color, &moves);
    bishopMoves(board, color, &moves);
    queenMoves(board, color, &moves);
    castlingMoves(board, color, &moves);

    return legal_moves.filterLegalMoves(board, color, &moves);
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

            if ((color == .white and to > 55) or (color == .black and to < 8)) {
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

fn castlingMoves(board: *const Board, color: Color, moves: *MoveList) void {
    const is_white = color == .white;

    const king_start: u6 = if (is_white) 4 else 60;
    const rook_ks: u6 = if (is_white) 7 else 63;
    const rook_qs: u6 = if (is_white) 0 else 56;

    const enemy = if (is_white) Color.black else Color.white;

    if ((board.pieces[@backingInt(color)][@backingInt(Piece.king)] & (ONE << king_start)) == 0) return;

    const attacks = board.attackedSquares(enemy);
    if (isSquareAttacked(attacks, king_start)) return;

    const occup = board.occupancy();

    const king_side_empty: u64 = ONE << (king_start + 1) | ONE << (king_start + 2);
    const king_side_right = if (is_white)
        board.castling.white_king_side
    else
        board.castling.black_king_side;

    const rooks = board.pieces[@backingInt(color)][@backingInt(Piece.rook)];

    if (king_side_right and (rooks & (ONE << rook_ks)) != 0 and
        (occup & king_side_empty) == 0 and
        !isSquareAttacked(attacks, king_start + 1) and
        !isSquareAttacked(attacks, king_start + 2))
    {
        moves.append(.{
            .from = king_start,
            .to = king_start + 2,
        });
    }

    // queen side
    const queen_side_empty: u64 =
        ONE << (king_start - 1) |
        ONE << (king_start - 2) |
        ONE << (king_start - 3);

    const queen_side_right = if (is_white)
        board.castling.white_queen_side
    else
        board.castling.black_queen_side;

    if (queen_side_right and (rooks & (ONE << rook_qs)) != 0 and
        (occup & queen_side_empty) == 0 and
        !isSquareAttacked(attacks, king_start - 1) and
        !isSquareAttacked(attacks, king_start - 2))
    {
        moves.append(.{
            .from = king_start,
            .to = king_start - 2,
        });
    }
}

fn knightMoves(board: *const Board, color: Color, moves: *MoveList) void {
    var k_bb = board.pieces[@backingInt(color)][@backingInt(Piece.knight)];

    const occup = ~getOccupancy(board, color);

    while (k_bb != 0) {
        const from: u6 = @intCast(@ctz(k_bb));
        k_bb &= k_bb - 1;

        const k = ONE << from;

        var all =
            ((k & ~FILE_H) << 17) |
            ((k & ~FILE_A) << 15) |
            ((k & ~FILE_H) >> 15) |
            ((k & ~FILE_A) >> 17) |
            ((k & ~FILE_G & ~FILE_H) << 10) |
            ((k & ~FILE_A & ~FILE_B) >> 10) |
            ((k & ~FILE_A & ~FILE_B) << 6) |
            ((k & ~FILE_G & ~FILE_H) >> 6);

        all &= occup;

        while (all != 0) {
            const to: u6 = @intCast(@ctz(all));
            all &= all - 1;

            moves.append(.{
                .from = from,
                .to = to,
            });
        }
    }
}

fn slidingMoves(board: *const Board, piece: Piece, color: Color, moves: *MoveList, directions: []const [2]i8) void {
    var bb = board.pieces[@backingInt(color)][@backingInt(piece)];

    const frien = getOccupancy(board, color);
    const enemy = getOccupancy(board, opposite(color));

    while (bb != 0) {
        const from: u6 = @intCast(@ctz(bb));
        bb &= bb - 1;

        const from_r = from / 8;
        const from_f = from % 8;

        for (directions) |dir| {
            var r = from_r + dir[0];
            var f = from_f + dir[1];

            while (r >= 0 and r < 8 and f >= 0 and f < 8) : ({
                r += dir[0];
                f += dir[1];
            }) {
                const to: u6 = @intCast(r * 8 + f);
                const target = ONE << to;

                if ((target & frien) != 0) break;

                moves.append(.{
                    .from = from,
                    .to = to,
                });

                if ((target & enemy) != 0) break;
            }
        }
    }
}

fn rookMoves(board: *const Board, color: Color, moves: *MoveList) void {
    slidingMoves(board, .rook, color, moves, &ROOK_DIRECTIONS);
}

fn bishopMoves(board: *const Board, color: Color, moves: *MoveList) void {
    slidingMoves(board, .bishop, color, moves, &BISHOP_DIRECTIONS);
}

fn queenMoves(board: *const Board, color: Color, moves: *MoveList) void {
    slidingMoves(board, .queen, color, moves, &QUEEN_DIRECTIONS);
}
