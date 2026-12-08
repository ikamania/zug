const std = @import("std");
const bb = @import("bit_board.zig");

pub const Color = enum(u1) { white, black };

pub const PieceType = enum(u3) { pawn, knight, bishop, rook, queen, king };

pub const Board = struct {
    pieces: [2][6]bb.BitBoard,

    pub fn empty() Board {
        return .{
            .pieces = std.mem.zeroes([2][6]bb.BitBoard),
        };
    }

    pub fn setPiece(
        self: *Board,
        color: Color,
        piece: PieceType,
        square: u6,
    ) void {
        bb.setBit(
            &self.pieces[@backingInt(color)][@backingInt(piece)],
            square,
        );
    }
};
