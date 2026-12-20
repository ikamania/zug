const std = @import("std");
const Board = @import("board.zig").Board;
const PieceInfo = @import("board.zig").PieceInfo;

pub const Fen = struct {
    const MAX_SIZE = 90;

    count: usize = 0,
    buffer: [MAX_SIZE]u8 = undefined,

    pub fn append(self: *Fen, char: u8) void {
        if (self.count >= MAX_SIZE) return; // ?

        self.buffer[self.count] = char;
        self.count += 1;
    }

    pub fn appendSlice(self: *Fen, string: []const u8) !void {
        if (string.len > MAX_SIZE - self.count) return error.BufferFull;

        @memcpy(self.buffer[self.count..][0..string.len], string);
        self.count += string.len;
    }

    pub fn appendInt(self: *Fen, value: anytype) !void {
        if (self.count >= MAX_SIZE) return error.BufferFull;

        // convert a value into formatted text and write it directly into an existing buffer
        const appended = try std.fmt.bufPrint(
            self.buffer[self.count..],
            "{d}",
            .{value},
        );
        self.count += appended.len;
    }

    pub fn slice(self: *Fen) []const u8 {
        return self.buffer[0..self.count];
    }
};

pub fn fromFen(fen: []const u8) !Board {
    var board = Board.empty();
    var parts = std.mem.tokenizeScalar(u8, fen, ' ');

    const placement = parts.next() orelse return error.InvalidPiecePlacement;

    var rank: usize = 7;
    var file: usize = 0;

    for (placement) |c| {
        if (c == '/') {
            if (file != 8) return error.InvalidFileCount;
            if (rank == 0) return error.InvalidRankCount;

            rank -= 1;
            file = 0;

            continue;
        }

        if (c >= '1' and c <= '8') {
            file += c - '0';

            if (file > 8) return error.InvalidFileCount;
            continue;
        }

        if (file >= 8) return error.InvalidFileCount;
        const squa = rank * 8 + file;
        const mask = @as(u64, 1) << @intCast(squa);

        const piece: PieceInfo = switch (c) {
            'P' => .{ .color = .white, .piece = .pawn },
            'R' => .{ .color = .white, .piece = .rook },
            'K' => .{ .color = .white, .piece = .king },
            'Q' => .{ .color = .white, .piece = .queen },
            'N' => .{ .color = .white, .piece = .knight },
            'B' => .{ .color = .white, .piece = .bishop },

            'p' => .{ .color = .black, .piece = .pawn },
            'r' => .{ .color = .black, .piece = .rook },
            'k' => .{ .color = .black, .piece = .king },
            'q' => .{ .color = .black, .piece = .queen },
            'n' => .{ .color = .black, .piece = .knight },
            'b' => .{ .color = .black, .piece = .bishop },

            else => return error.InvalidPieceChar,
        };
        board.pieces[@backingInt(piece.color)][@backingInt(piece.piece)] |= mask;

        file += 1;
    }
    if (rank != 0) return error.InvalidRankCount;
    if (file != 8) return error.InvalidFileCount;

    const active_color = parts.next() orelse return error.MissingField;

    if (active_color.len != 1) return error.InvalidActiveColor;

    board.side_to_move = switch (active_color[0]) {
        'w' => .white,
        'b' => .black,
        else => return error.InvalidActiveColor,
    };

    const castling = parts.next() orelse return error.MissingField;
    if (castling[0] != '-') {
        for (castling) |c| {
            switch (c) {
                'K' => board.castling.white_king_side = true,
                'Q' => board.castling.white_queen_side = true,
                'k' => board.castling.black_king_side = true,
                'q' => board.castling.black_queen_side = true,
                else => return error.InvalidCastlingRights,
            }
        }
    }

    const en_passant = parts.next() orelse return error.MissingField;
    if (en_passant.len == 1 and en_passant[0] == '-') {
        board.en_passant = null;
    } else {
        if (en_passant.len != 2) return error.InvalidEnPassant;

        if (en_passant[0] < 'a' or en_passant[0] > 'h') return error.InvalidEnPassant;
        if (en_passant[1] != '3' and en_passant[1] != '6') return error.InvalidEnPassant;

        const f_ep: u6 = @intCast(en_passant[0] - 'a');
        const r_ep: u6 = @intCast(en_passant[1] - '1');

        board.en_passant = r_ep * 8 + f_ep;
    }

    const halfmove = parts.next() orelse return error.MissingField;
    board.halfmove_clock = std.fmt.parseInt(
        u16,
        halfmove,
        10,
    ) catch return error.InvalidHalfmoveClock;

    const fullmove = parts.next() orelse return error.MissingField;
    board.fullmove_clock = std.fmt.parseInt(
        u16,
        fullmove,
        10,
    ) catch return error.InvalidFullmoveClock;

    if (board.fullmove_clock == 0) return error.InvalidFullmoveClock;

    return board;
}

pub fn toFen(board: *const Board) ![]const u8 {
    var fen: Fen = .{};

    var rank: usize = 7;

    const piece_chars = [2][6]u8{ // order depends on piece enum
        .{ 'P', 'N', 'B', 'R', 'Q', 'K' },
        .{ 'p', 'n', 'b', 'r', 'q', 'k' },
    };

    while (true) : (rank -= 1) {
        var empty_count: u8 = 0; // u8 so '0' + x works

        for (0..8) |file| {
            const squa = rank * 8 + file;
            const mask = @as(u64, 1) << @intCast(squa);

            var found = false;

            for (0..2) |color| {
                for (0..6) |piece| {
                    if ((board.pieces[color][piece] & mask) != 0) {
                        if (empty_count > 0) {
                            fen.append('0' + empty_count);
                            empty_count = 0;
                        }

                        fen.append(piece_chars[color][piece]);

                        found = true;
                        break;
                    }
                }
                if (found) break;
            }
            if (!found) empty_count += 1;
        }
        if (empty_count > 0) fen.append('0' + empty_count);
        if (rank == 0) break;

        fen.append('/');
    }

    fen.append(' '); // color
    fen.append(if (board.side_to_move == .white) 'w' else 'b');

    fen.append(' '); // castling rights
    const c = board.castling;
    const s = fen.slice().len;

    // order matters
    if (c.white_king_side) fen.append('K');
    if (c.white_queen_side) fen.append('Q');
    if (c.black_king_side) fen.append('k');
    if (c.black_queen_side) fen.append('q');

    if (fen.slice().len == s) fen.append('-');

    fen.append(' '); // en passant
    if (board.en_passant) |square| {
        const f = square % 8;
        const r = square / 8;

        fen.append('a' + @as(u8, @intCast(f)));
        fen.append('1' + @as(u8, @intCast(r)));
    } else {
        fen.append('-');
    }

    fen.append(' '); // halfmove clock
    try fen.appendInt(board.halfmove_clock);

    fen.append(' '); // fullmove clock
    try fen.appendInt(board.fullmove_clock);

    return fen.slice();
}
