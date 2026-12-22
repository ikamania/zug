const Piece = @import("../board/piece.zig").Piece;

pub const Move = struct {
    from: u6,
    to: u6,
    promotion: ?Piece = null,

    pub fn toUci(self: Move) [5]u8 {
        const a: u8 = 'a';
        const b: u8 = '1';

        var result: [5]u8 = .{
            a + self.from % 8,
            b + self.from / 8,
            a + self.to % 8,
            b + self.to / 8,
            0,
        };

        if (self.promotion) |piece| {
            result[4] = switch (piece) {
                .queen => 'q',
                .rook => 'r',
                .bishop => 'b',
                .knight => 'n',
                .pawn, .king => unreachable,
            };
        }

        return result;
    }
};

pub fn squareToInt(square: []const u8) !u6 {
    if (square.len != 2) return error.InvalidSquare;

    const file = square[0] - 'a';
    const rank = square[1] - '1';

    if (file > 7 or rank > 7) return error.InvalidSquare;

    return @intCast(rank * 8 + file);
}
