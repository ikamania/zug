const std = @import("std");

const Board = @import("../board/board.zig").Board;
const MoveList = @import("../moves/move_list.zig").MoveList;
const SearchWorker = @import("search_worker.zig").SearchWorker;
const SearchResult = @import("../search/search.zig").SearchResult;

const generateMoves = @import("../moves/move_generation.zig").generateMoves;

pub const MAX_THREADS = 16;

pub const SearchManager = struct {
    stop_requested: std.atomic.Value(bool) = .init(false),
    next_move: std.atomic.Value(usize) = undefined,

    workers: [MAX_THREADS]SearchWorker = undefined,
    active_workers: usize = 0,

    moves: MoveList = undefined,

    pub fn start(self: *SearchManager, board: *Board, depth: u8, thread_count: usize) !void {
        if (thread_count == 0 or thread_count > MAX_THREADS)
            return error.InvalidThreadCount;

        self.stop();
        self.join();

        self.stop_requested.store(false, .monotonic);
        self.next_move.store(0, .monotonic);
        self.active_workers = 0;

        self.moves.clear();
        self.moves = generateMoves(board, board.side_to_move);

        if (self.moves.count == 0)
            return;
        const moves = self.moves.items();

        for (0..thread_count) |i| {
            self.workers[i] = SearchWorker.init(
                &self.stop_requested,
                &self.next_move,
                board,
                moves,
                depth,
            );

            try self.workers[i].start();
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
