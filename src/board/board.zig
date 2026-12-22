const std = @import("std");
const bb = @import("bit_board.zig");

const Color = @import("color.zig").Color;
const Piece = @import("piece.zig").Piece;

const Move = @import("../moves/move.zig").Move;
const Undo = @import("undo.zig").Undo;
const Castling = @import("undo.zig").Castling;

const attac = @import("../attacks/attacks.zig");

pub const PieceInfo = struct {
    color: Color,
    piece: Piece,
};

pub const Board = struct {
    pieces: [2][6]bb.BitBoard,

    side_to_move: Color,
    castling: Castling,
    en_passant: ?u6,
    halfmove_clock: u16, // reset to zero if capture of pawn move
    fullmove_clock: u16, // starts from one increment by one when black moves
    // need to save this info in Undo struct

    pub fn empty() Board {
        return .{
            .pieces = std.mem.zeroes([2][6]bb.BitBoard),
            .side_to_move = .white,
            .castling = .{},
            .en_passant = null,
            .halfmove_clock = 0,
            .fullmove_clock = 1, // starts from one
        };
    }

    pub fn reset(self: *Board) void {
        self.* = Board.empty();
    }

    pub fn changeSideToMove(self: *Board) void {
        self.side_to_move = if (self.side_to_move == .white) .black else .white;
    }

    pub fn setPiece(self: *Board, color: Color, piece: Piece, square: u6) void {
        bb.setBit(
            &self.pieces[@backingInt(color)][@backingInt(piece)],
            square,
        );
    }

    pub fn removePiece(self: *Board, color: Color, piece: Piece, square: u6) void {
        bb.clearBit(
            &self.pieces[@backingInt(color)][@backingInt(piece)],
            square,
        );
    }

    pub fn getPieceAt(self: *const Board, square: u6) ?PieceInfo {
        const mask = @as(u64, 1) << square;

        for (self.pieces, 0..) |color_pieces, color_index| {
            for (color_pieces, 0..) |piece, piece_index| {
                if ((piece & mask) != 0) {
                    return .{
                        .color = @fromBackingInt(@intCast(color_index)),
                        .piece = @fromBackingInt(@intCast(piece_index)),
                    };
                }
            }
        }
        return null;
    }

    pub fn occupancy(self: *const Board) u64 {
        var occupied: u64 = 0;

        for (self.pieces) |color| {
            for (color) |piece| {
                occupied |= piece;
            }
        }
        return occupied;
    }

    // return attacked squares by specified color
    pub fn attackedSquares(self: *const Board, color: Color) u64 {
        var attacks: u64 = 0;
        const occupied: u64 = self.occupancy();

        for (self.pieces[@backingInt(color)], 0..) |piece_bb, index| {
            var pieces = piece_bb;
            const piece: Piece = @fromBackingInt(@intCast(index));

            while (pieces != 0) {
                const square: u6 = @intCast(@ctz(pieces));
                pieces &= pieces - 1;

                attacks |= switch (piece) {
                    .pawn => attac.pawnAttacks(square, color == .white),
                    .knight => attac.knightAttacks(square),
                    .bishop => attac.bishopAttacks(square, occupied),
                    .rook => attac.rookAttacks(square, occupied),
                    .queen => attac.queenAttacks(square, occupied),
                    .king => attac.kingAttacks(square),
                };
            }
        }

        return attacks;
    }

    pub fn makeMove(self: *Board, move: Move) Undo {
        const moving = self.getPieceAt(move.from).?;
        const captur = self.getPieceAt(move.to);

        const is_castling = moving.piece == .king and
            @abs(@as(i16, move.to) - @as(i16, move.from)) == 2;

        const undo = Undo{
            .moving_piece = moving.piece,
            .moving_color = moving.color,
            .captured_piece = if (captur) |p| p.piece else null,
            .captured_color = if (captur) |p| p.color else null,
            .is_castling = is_castling,
            .previous_castling = self.castling,
        };
        self.updateCastlingRights(moving, move.from, captur, move.to);

        self.removePiece(moving.color, moving.piece, move.from);

        if (captur) |p| {
            self.removePiece(p.color, p.piece, move.to);
        }
        const piece = if (move.promotion) |promotion|
            promotion
        else
            moving.piece;

        if (is_castling) {
            const king_side = move.to > move.from;

            const rook_f: u6 = if (king_side) move.from + 3 else move.from - 4;
            const rook_t: u6 = if (king_side) move.from + 1 else move.from - 1;

            self.removePiece(moving.color, .rook, rook_f);
            self.setPiece(moving.color, .rook, rook_t);
        }

        self.setPiece(moving.color, piece, move.to);
        self.changeSideToMove();

        return undo;
    }

    pub fn undoMove(self: *Board, move: Move, undo: Undo) void {
        const placed_piece = move.promotion orelse undo.moving_piece;

        self.removePiece(undo.moving_color, placed_piece, move.to);
        self.setPiece(undo.moving_color, undo.moving_piece, move.from);

        if (undo.is_castling) {
            const king_side = move.to > move.from;

            const rook_from: u6 = if (king_side) move.from + 3 else move.from - 4;
            const rook_to: u6 = if (king_side) move.from + 1 else move.from - 1;

            self.removePiece(undo.moving_color, .rook, rook_to);
            self.setPiece(undo.moving_color, .rook, rook_from);
        }

        if (undo.captured_piece) |piece| {
            if (undo.captured_color) |color| {
                self.setPiece(color, piece, move.to);
            }
        }

        self.castling = undo.previous_castling;
        self.changeSideToMove();
    }

    fn updateCastlingRights(self: *Board, moving: PieceInfo, from: u6, captured: ?PieceInfo, to: u6) void {
        if (moving.piece == .king) {
            if (moving.color == .white) {
                self.castling.white_king_side = false;
                self.castling.white_queen_side = false;
            } else {
                self.castling.black_king_side = false;
                self.castling.black_queen_side = false;
            }
        }

        if (moving.piece == .rook) {
            self.removeCastlingRight(moving.color, from);
        }

        if (captured) |piece| {
            if (piece.piece == .rook) {
                self.removeCastlingRight(piece.color, to);
            }
        }
    }

    fn removeCastlingRight(self: *Board, color: Color, square: u6) void {
        if (color == .white) {
            if (square == 7) self.castling.white_king_side = false;
            if (square == 0) self.castling.white_queen_side = false;
        } else {
            if (square == 63) self.castling.black_king_side = false;
            if (square == 56) self.castling.black_queen_side = false;
        }
    }
};
