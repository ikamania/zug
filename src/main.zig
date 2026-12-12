const std = @import("std");

const Board = @import("board/board.zig").Board;
const print = @import("utils/printer.zig");
const attac = @import("attacks/attacks.zig");

pub fn main() !void {
    var b = Board.empty();
    const p = 0;

    b.setPiece(.white, .bishop, p);

    print.printBoard(
        &b,
        attac.bishopAttacks(p),
    );
}
