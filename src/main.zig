const std = @import("std");

const Board = @import("board/board.zig").Board;
const print = @import("utils/printer.zig");

pub fn main() !void {
    var b = Board.empty();

    b.setPiece(.white, .bishop, 0);

    print.printBoard(&b, 0);
}
