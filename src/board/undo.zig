const Piece = @import("piece.zig").Piece;
const Color = @import("color.zig").Color;

pub const Undo = struct {
    moving_piece: Piece,
    moving_color: Color,
    captured_piece: ?Piece,
    captured_color: ?Color,
    is_castling: bool,
};
