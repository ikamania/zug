const std = @import("std");

const Board = @import("../board/board.zig").Board;
const SearchWorker = @import("search_worker.zig").SearchWorker;

pub const MAX_THREADS = 16;

pub const SearchManager = struct {
    stop_requested: std.atomic.Value(bool) = .init(false),

    workers: [MAX_THREADS]SearchWorker = undefined,
    active_workers: usize = 0,

    pub fn start(self: *SearchManager, board: *const Board, depth: u8, thread_count: usize) !void {
        if (thread_count == 0 or thread_count > MAX_THREADS)
            return error.InvalidThreadCount;

        self.stop();
        self.join();

        self.stop_requested.store(false, .monotonic);
        self.active_workers = thread_count;

        for (0..thread_count) |i| {
            self.workers[i] = SearchWorker.init(&self.stop_requested);

            try self.workers[i].start(board, depth);
            self.active_workers += 1;
        }
    }

    pub fn join(self: *SearchManager) void {
        for (self.workers[0..self.active_workers]) |*worker| {
            worker.join();
        }

        self.active_workers = 0;
    }

    pub fn stop(self: *SearchManager) void {
        self.stop_requested.store(true, .monotonic);
    }
};
