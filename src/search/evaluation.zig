const Board = @import("../board/board.zig").Board;
const PieceValues = @import("../board/piece.zig").PieceValues;

pub fn evaluate(board: *Board) i32 {
    var score: i32 = 0;

    score += Material(board);

    return if (board.side_to_move == .white)
        score
    else
        -score;
}

pub fn Material(board: *Board) i32 {
    var score: i32 = 0;

    for (0..5) |i| {
        const x = PieceValues[i];

        score += @popCount(board.pieces[@backingInt(.white)][i]) * x;
        score -= @popCount(board.pieces[@backingInt(.black)][i]) * x;
    }

    return score;
}
