const std = @import("std");

const Move = @import("../moves/move.zig").Move;
const Board = @import("../board/board.zig").Board;

const generateMoves = @import("../moves/move_generation.zig").generateMoves;
const eveluate = @import("evaluation.zig").evaluate;

pub const INF: i32 = 1000000;

pub const SearchResult = struct {
    best_move: Move,
    score: i32 = -INF,
    depth: u8,
};

pub fn search(
    board: *Board,
    depth: u8,
    stop_requested: *const std.atomic.Value(bool),
) i32 {
    if (depth == 0) return eveluate(board);

    const moves = generateMoves(board, board.side_to_move);
    if (moves.count == 0) return eveluate(board);

    var best_score: i32 = -INF;

    for (moves.items()) |move| {
        if (stop_requested.load(.monotonic))
            return 0;

        const undo = board.makeMove(move);

        const score = -search(board, depth - 1, stop_requested);

        board.undoMove(move, undo);

        best_score = if (best_score > score) best_score else score;
    }

    return best_score;
}
