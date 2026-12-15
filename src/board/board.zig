const std = @import("std");
const bb = @import("bit_board.zig");

const Color = @import("color.zig").Color;
const Piece = @import("piece.zig").Piece;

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
        piece: Piece,
        square: u6,
    ) void {
        bb.setBit(
            &self.pieces[@backingInt(color)][@backingInt(piece)],
            square,
        );
    }

    pub fn occupancy(self: *Board) u64 {
        var occupied: u64 = 0;

        for (self.pieces) |color| {
            for (color) |piece| {
                occupied |= piece;
            }
        }
        return occupied;
    }
};
