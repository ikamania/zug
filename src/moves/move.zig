const Piece = @import("../board/piece.zig").Piece;

pub const Move = struct {
    from: u6,
    to: u6,
    promotion: ?Piece = null,
};
