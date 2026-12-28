const std = @import("std");

const Board = @import("../board/board.zig").Board;
const MoveList = @import("../moves/move_list.zig").MoveList;
const SearchWorker = @import("search_worker.zig").SearchWorker;
const SearchResult = @import("../search/search.zig").SearchResult;

const generateMoves = @import("../moves/move_generation.zig").generateMoves;

pub const MAX_THREADS = 16;

pub const SearchManager = struct {
    thread: ?std.Thread = null,

    stop_requested: std.atomic.Value(bool) = .init(false),
    quit_requested: std.atomic.Value(bool) = .init(false),
    workers_done: std.atomic.Value(usize) = .init(0),

    workers: [MAX_THREADS]SearchWorker = undefined,
    workers_count: usize = 0,

    board: Board = undefined,
    depth: u8 = undefined,

    thread_count: usize = 0,
    workers_paused: usize = 0,

    is_active: bool = false,

    pub fn start(
        self: *SearchManager,
        board: Board,
        depth: u8,
        thread_count: usize,
    ) !void {
        if (self.thread == null) {
            self.thread = try std.Thread.spawn(
                .{},
                run,
                .{self},
            );
        }

        self.board = board;
        self.depth = depth;
        self.thread_count = thread_count;

        if (self.workers_count < thread_count) {
            for (0..thread_count - self.workers_count) |_| {
                self.spawnWorker();
            }
        }
        for (self.workers[0..thread_count]) |*worker| {
            try worker.start();
        }
        self.workers_paused = @max(0, self.workers_count - thread_count);
    }

    fn run(self: *SearchManager) !void {
        while (!self.quit_requested.load(.monotonic)) {
            if (self.workers_done.load(.monotonic) != self.workers_count - self.workers_paused) continue;

            var result: SearchResult = .{
                .best_move = undefined,
                .depth = self.depth,
            };

            const paused = self.workers_paused;
            for (self.workers[0 .. self.workers_count - paused]) |*worker| {
                if (!worker.paused and worker.score > result.score) {
                    result.best_move = worker.best_move orelse continue;
                    result.score = worker.score;
                }
                worker.pause();
                self.workers_paused += 1;
            }

            self.stop();
            // output here
        }
    }

    fn spawnWorker(self: *SearchManager) void {
        self.workers[self.workers_count] = SearchWorker.init(
            &self.quit_requested,
            &self.board,
            self.depth,
        );
        self.workers_count += 1;
    }

    fn startWorker(self: *SearchManager, index: u8) void {
        if (index >= self.workers_count) return;

        try self.workers[index].start();
        self.workers_count += 1;
    }

    fn join(self: *SearchManager) void {
        if (self.thread) |thread| {
            thread.join();
            self.thread = null;
        }

        for (self.workers[0..self.workers_count]) |*worker| {
            worker.join();
        }

        self.workers_count = 0;
    }

    pub fn stop(self: *SearchManager) void {
        self.stop_requested.store(true, .monotonic);
    }

    pub fn quit(self: *SearchManager) void {
        self.quit_requested.store(true, .monotonic);

        self.join();
    }
};
