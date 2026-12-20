const Move = @import("../moves/move.zig").Move;
const Board = @import("../board/board.zig").Board;

pub const SearchResult = struct {
    best_move: Move,
    score: i32,
    depth: u8,
};

pub fn searchPosition(_: *Board, depth: u8) SearchResult {
    return .{
        .best_move = .{ .from = 0, .to = 1 },
        .score = 100,
        .depth = depth,
    };
}
