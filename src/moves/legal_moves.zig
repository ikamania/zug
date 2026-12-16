const Board = @import("../board/board.zig").Board;
const Piece = @import("../board/piece.zig").Piece;
const Color = @import("../board/color.zig").Color;
const Move = @import("move.zig").Move;
const MoveList = @import("move_list.zig").MoveList;

pub fn filterLegalMoves(board: *Board, color: Color, moves: *const MoveList) MoveList {
    var legal_moves = MoveList{};

    for (moves.items()) |move| {
        if (isLegalMove(board, color, move)) {
            legal_moves.append(move);
        }
    }

    return legal_moves;
}

fn isLegalMove(board: *Board, color: Color, move: Move) bool {
    const undo = board.makeMove(move);

    const atta = board.attackedSquares(
        if (color == .white) .black else .white,
    );
    const king = board.pieces[@backingInt(color)][@backingInt(Piece.king)];
    board.undoMove(move, undo);

    if ((king & atta) != 0) {
        return false;
    }
    return true;
}
