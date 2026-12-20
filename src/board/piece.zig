pub const Piece = enum(u3) {
    pawn,
    knight,
    bishop,
    rook,
    queen,
    king,
};

pub const PieceValues = [5]i32{
    100,
    320,
    330,
    500,
    900,
};
