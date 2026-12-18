const Piece = @import("../board/piece.zig").Piece;

pub const Move = struct {
    from: u6,
    to: u6,
    promotion: ?Piece = null,
};

pub fn squareToInt(square: []const u8) !u6 {
    if (square.len != 2) return error.InvalidSquare;

    const file = square[0] - 'a';
    const rank = square[0] - '1';

    if (file > 7 or rank > 7) return error.InvalidSquare;

    return @intCast(rank * 8 + file);
}
