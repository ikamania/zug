const std = @import("std");

const Board = @import("board/board.zig").Board;
const print = @import("utils/printer.zig");
const attac = @import("attacks/attacks.zig");
const genmo = @import("moves/move_generation.zig");
const movel = @import("moves/move_list.zig");
const fen = @import("board/fen.zig");

pub fn main() !void {
    const f_1: []const u8 = "rnbqkbnr/pppppppp/8/8/8/8/PPPPqPPP/RNBQKBNR w KQkq - 0 1";
    var b_1: Board = try fen.fromFen(f_1);

    std.debug.print("\n{any}\n", .{b_1});
    print.printBoard(
        &b_1,
        0,
    );

    const f_2 = try fen.toFen(&b_1);
    var b_2: Board = try fen.fromFen(f_2);

    std.debug.print("\n{any}\n", .{b_2});
    print.printBoard(
        &b_2,
        0,
    );
}
