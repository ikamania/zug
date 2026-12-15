const Board = @import("../board/board.zig").Board;
const Color = @import("../board/color.zig").Color;
const Move = @import("move.zig").Move;
const MoveList = @import("move_list.zig").MoveList;

pub fn filterLegalMoves(
    board: *const Board,
    color: Color,
    moves: MoveList,
) MoveList {
    var legal_moves = MoveList{};

    for (moves) |move| {
        if (isLegalMove(board, color, move)) {
            legal_moves.append(move);
        }
    }

    return legal_moves;
}

fn isLegalMove(board: *const Board, color: Color, move: Move) bool {
    // 1. create a temporary board copy.
    // 2. apply the move.
    // 3. find the moving side's king.
    // 4. check whether the opponent attacks the king.
    // 5. return true if the king is safe.

    return true;
}
