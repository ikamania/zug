const Move = @import("move.zig").Move;

pub const MAX_MOVES = 218;

pub const MoveList = struct {
    moves: [MAX_MOVES]Move = undefined,
    count: usize = 0,

    pub fn append(self: *MoveList, move: Move) void {
        self.moves[self.count] = move;
        self.count += 1;
    }

    pub fn clear(self: *MoveList) void {
        self.count = 0;
    }

    pub fn items(self: *const MoveList) []const Move {
        return self.moves[0..self.count];
    }
};
