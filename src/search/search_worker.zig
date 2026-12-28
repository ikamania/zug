const std = @import("std");

const Board = @import("../board/board.zig").Board;
const MoveList = @import("../moves/move_list.zig").MoveList;
const Move = @import("../moves/move.zig").Move;

const search = @import("search.zig");

pub const SearchWorker = struct {
    thread: ?std.Thread = null,

    quit_requested: *const std.atomic.Value(bool),
    board: *Board,

    paused: bool = false,

    best_move: ?Move = null,
    score: i32 = -search.INF,
    depth: u8,

    pub fn init(
        quit_requested: *const std.atomic.Value(bool),
        board: *Board,
        depth: u8,
    ) SearchWorker {
        return .{
            .quit_requested = quit_requested,
            .board = board,
            .depth = depth,
        };
    }

    pub fn start(self: *SearchWorker) !void {
        if (self.thread) |_|
            self.unpause()
        else
            self.thread = try std.Thread.spawn(.{}, run, .{self});
    }

    pub fn pause(self: *SearchWorker) void {
        self.paused = true;
    }

    pub fn unpause(self: *SearchWorker) void {
        self.paused = false;
    }

    pub fn join(self: *SearchWorker) void {
        if (self.thread) |thread| {
            thread.join();
            self.thread = null;
        }
    }

    pub fn run(self: *SearchWorker) void {
        while (!self.quit_requested.load(.monotonic)) {
            if (self.paused) continue;

            // std.debug.print("running! {any}\n", .{self.thread});
            // const index = self.next_move.fetchAdd(1, .monotonic);
            // if (index >= self.main_moves.len)
            //     break;
            //
            // const move = self.main_moves[index];
            // const undo = self.board.makeMove(move);
            //
            // const score = -search.search(&self.board, self.depth - 1, self.stop_requested);
            //
            // self.board.undoMove(move, undo);
            //
            // if (self.score < score) {
            //     self.best_move = move;
            //     self.score = score;
            // }
            // std.debug.print("paused! {any}\n", .{self.thread});
        }

        // std.debug.print("{any} {d}\n", .{ self.best_move, self.score });
    }
};
