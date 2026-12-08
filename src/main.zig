const std = @import("std");
const Board = @import("board/board.zig").Board;

pub fn main() !void {
    var b = Board.empty();

    b.setPiece(.white, .bishop, 0);

    for (0..8) |rank| {
        for (0..8) |file| {
            const square = rank * 8 + file;
            var found = false;

            for (b.pieces) |color| {
                for (color) |piece| {
                    if ((piece & (@as(u64, 1) << @intCast(square))) != 0) {
                        std.debug.print("S ", .{});

                        found = true;
                        break;
                    }
                }
                if (found) break;
            }
            if (!found) std.debug.print("X ", .{});
        }
        std.debug.print("\n", .{});
    }
}
