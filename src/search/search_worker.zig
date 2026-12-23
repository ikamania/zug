const std = @import("std");

const Board = @import("../board/board.zig").Board;
const MoveList = @import("../moves/move_list.zig").MoveList;
const Move = @import("../moves/move.zig").Move;

const search = @import("search.zig");

pub const SearchWorker = struct {
    thread: ?std.Thread = null,
    stop_requested: *const std.atomic.Value(bool),
    next_move: *std.atomic.Value(usize),

    board: Board,
    main_moves: []const Move,

    best_move: ?Move = null,
    score: i32 = -search.INF,
    depth: u8,

    pub fn init(
        stop_requested: *const std.atomic.Value(bool),
        next_move: *std.atomic.Value(usize),
        board: *const Board,
        main_moves: []const Move,
        depth: u8,
    ) SearchWorker {
        return .{
            .stop_requested = stop_requested,
            .next_move = next_move,
            .board = board.*,
            .main_moves = main_moves,
            .depth = depth,
        };
    }

    pub fn start(self: *SearchWorker) !void {
        self.thread = try std.Thread.spawn(.{}, run, .{self});
    }

    pub fn join(self: *SearchWorker) void {
        if (self.thread) |thread| {
            thread.join();
            self.thread = null;
        }
    }

    pub fn run(self: *SearchWorker) void {
        while (!self.stop_requested.load(.monotonic)) {
            const index = self.next_move.fetchAdd(1, .monotonic);
            if (index >= self.main_moves.len)
                break;

            const move = self.main_moves[index];
            const undo = self.board.makeMove(move);

            const score = -search.search(&self.board, self.depth - 1, self.stop_requested);

            self.board.undoMove(move, undo);

            if (self.score < score) {
                self.best_move = move;
                self.score = score;
            }
        }
    }
};
