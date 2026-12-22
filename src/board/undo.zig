const Piece = @import("piece.zig").Piece;
const Color = @import("color.zig").Color;

pub const Castling = struct {
    white_king_side: bool = false,
    black_king_side: bool = false,
    white_queen_side: bool = false,
    black_queen_side: bool = false,
};

pub const Undo = struct {
    moving_piece: Piece,
    moving_color: Color,
    captured_piece: ?Piece,
    captured_color: ?Color,
    is_castling: bool,
    previous_castling: Castling,
};
