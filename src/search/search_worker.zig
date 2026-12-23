const std = @import("std");

const Board = @import("../board/board.zig").Board;
const search = @import("search.zig");

pub const SearchWorker = struct {
    thread: ?std.Thread = null,
    stop_requested: *const std.atomic.Value(bool),

    board: Board = Board.empty(),
    depth: u8 = 1,

    result: ?search.SearchResult = null,

    pub fn init(stop_requested: *const std.atomic.Value(bool)) SearchWorker {
        return .{
            .stop_requested = stop_requested,
        };
    }

    pub fn start(self: *SearchWorker, board: *const Board, depth: u8) !void {
        self.join();

        self.board = board.*;
        self.depth = depth;
        self.result = null;

        self.thread = try std.Thread.spawn(.{}, run, .{self});
    }

    pub fn join(self: *SearchWorker) void {
        if (self.thread) |thread| {
            thread.join();
            self.thread = null;
        }
    }

    pub fn run(self: *SearchWorker) void {
        std.debug.print("{d}\n", .{self.depth});
    }
};
