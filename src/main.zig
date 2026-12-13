const std = @import("std");

const Board = @import("board/board.zig").Board;
const print = @import("utils/printer.zig");
const attac = @import("attacks/attacks.zig");
const genmo = @import("moves/move_generation.zig");
const movel = @import("moves/move_list.zig");

pub fn main() !void {
    var b = Board.empty();
    const p = 10;

    b.setPiece(.white, .pawn, p);
    b.setPiece(.white, .pawn, p + 5);
    b.setPiece(.black, .pawn, 19);

    const moves = genmo.generateMoves(&b, .white);

    print.printBoard(
        &b,
        0,
    );

    var i: usize = 0;

    while (i < moves.count) : (i += 1) {
        const move = moves.moves[i];

        std.debug.print("From: {d}, To: {d}\n", .{
            move.from,
            move.to,
        });
    }
}
