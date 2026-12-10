const PieceType = @import("../board/board.zig").PieceType;

pub const Move = struct {
    from: u6,
    to: u6,
    promotion: ?PieceType = null,
};
