const std = @import("std");

const Board = @import("board/board.zig").Board;
const print = @import("board/printer.zig");

pub fn main() !void {
    var b = Board.empty();

    b.setPiece(.white, .bishop, 0);

    print.print(&b);
}
