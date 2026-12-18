const std = @import("std");

const Board = @import("../board/board.zig").Board;

pub fn uci(stdout: anytype) !void {
    try stdout.print("id name Zug\n", .{});
    try stdout.print("id author Irakli Mania\n", .{});
    try stdout.print("uciok\n", .{});
}

pub fn ucinewgame(board: *Board) void {
    board.reset();
}

pub fn setoption() void {}

pub fn position() void {}

pub fn go() void {}

pub fn stop() void {}

pub fn ponderhit() void {}
