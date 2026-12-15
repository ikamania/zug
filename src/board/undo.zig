const Piece = @import("piece.zig").Piece;

pub const Undo = struct {
    captured_piece: ?Piece,
};
