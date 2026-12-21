const Move = @import("../moves/move.zig").Move;
const Board = @import("../board/board.zig").Board;

const generateMoves = @import("../moves/move_generation.zig").generateMoves;
const eveluate = @import("evaluation.zig").evaluate;

const INF: i32 = 1000000;

pub const SearchResult = struct {
    best_move: Move,
    score: i32,
    depth: u8,
};

pub fn search(board: *Board, depth: u8) i32 {
    if (depth == 0) return eveluate(board);

    const moves = generateMoves(board, board.side_to_move);

    var best_score: i32 = -INF;

    for (moves.items()) |move| {
        const undo = board.makeMove(move);

        const score = -search(board, depth - 1);

        board.undoMove(move, undo);

        best_score = if (best_score > score) best_score else score;
    }

    return best_score;
}

pub fn searchPosition(board: *Board, depth: u8) SearchResult {
    var result = SearchResult{
        .best_move = undefined,
        .score = -INF,
        .depth = depth,
    };

    const moves = generateMoves(board, board.side_to_move);

    for (moves.items()) |move| {
        const undo = board.makeMove(move);

        const score = -search(board, depth - 1);

        board.undoMove(move, undo);

        if (score > result.score) {
            result.best_move = move;
            result.score = score;
        }
    }

    return result;
}
