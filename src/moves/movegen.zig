const Board = @import("../board/board.zig").Board;
const Color = @import("../board/board.zig").Color;
const Move = @import("move.zig").Move;
const MoveList = @import("move_list.zig").MoveList;

const FILE_A: u64 = 0x0101010101010101;
const FILE_H: u64 = 0x8080808080808080;

const RANK_2: u64 = 0x000000000000FF00;
const RANK_7: u64 = 0x00FF000000000000;
const RANK_1: u64 = 0x00000000000000FF;

fn opposite(color: Color) Color {
    return if (color == .white) return .black else .white;
}

fn getOccupancy(board: *const Board, color: Color) u64 {
    var occupancy: u64 = 0;

    for (board.pieces[color]) |piece| {
        occupancy |= piece;
    }
    return occupancy;
}

fn getAllOccupancy(board: *Board) u64 {
    return getOccupancy(board, .white) | getOccupancy(board, .black);
}

pub fn generateMoves(board: *const Board, color: Color) MoveList {
    var moves = MoveList{};

    pawnMoves(&board, color, &moves);

    return moves;
}

fn pawnMoves(board: *const Board, color: Color, moves: *MoveList) void {
    var pawns = board.pieces[color][.pawn];

    const enemy = board.getOccupancy(opposite(color));
    const occup = board.getOccupancy(color) | enemy;
    const empty = ~occup;

    while (pawns != 0) {
        const square = @ctz(pawns); // count trailing zeroes

        pawns &= pawns - 1;

        if (color == .white) {
            var single = (pawns << 8) & empty;
            var double = (((pawns & RANK_2) << 8) & empty);
            double = (double << 8) & empty;

            var l = ((pawns & ~FILE_A) << 7) & enemy;
            var r = ((pawns & ~FILE_H) << 9) & enemy;
        } else {
            var single = (pawns >> 8) & empty;
            var double = (((pawns & RANK_7) >> 8) & empty);
            double = (double >> 8) & empty;

            var l = ((pawns & ~FILE_A) >> 9) & enemy;
            var r = ((pawns & ~FILE_H) >> 7) & enemy;
        }
    }
}
