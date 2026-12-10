fn bit(square: u6) u64 {
    return @as(u64, 1) << square;
}

fn file(square: u6) usize {
    return square % 8;
}

fn rank(square: u6) usize {
    return square / 8;
}

fn horizontalAttacks(attacks: *u64, square: u6, f: usize, r: usize) void {
    for (1..8) |i| {
        if (r + i < 8) attacks.* |= @as(u64, 1) << @intCast(square + 8 * i);
        if (f + i < 8) attacks.* |= @as(u64, 1) << @intCast(square + i);

        if (r >= i) attacks.* |= @as(u64, 1) << @intCast(square - 8 * i);
        if (f >= i) attacks.* |= @as(u64, 1) << @intCast(square - i);
    }
}

fn diagonalAttacks(attacks: *u64, square: u6, f: usize, r: usize) void {
    for (1..8) |i| {
        if (r + i < 8) {
            if (f + i < 8) attacks.* |= @as(u64, 1) << @intCast(square + 9 * i);
            if (f >= i) attacks.* |= @as(u64, 1) << @intCast(square + 7 * i);
        }
        if (r >= i) {
            if (f + i < 8) attacks.* |= @as(u64, 1) << @intCast(square - 7 * i);
            if (f >= i) attacks.* |= @as(u64, 1) << @intCast(square - 9 * i);
        }
    }
}

pub fn pawnAttacks(square: u6, is_white: bool) u64 {
    const r = rank(square);
    const f = file(square);

    var attacks: u64 = 0;

    if (is_white) {
        if (f > 0 and r < 7)
            attacks |= @as(u64, 1) << (square + 7);

        if (f < 7 and r < 7)
            attacks |= @as(u64, 1) << (square + 9);
    } else {
        if (f > 0 and r > 0)
            attacks |= @as(u64, 1) << (square - 7);

        if (f < 7 and r > 0)
            attacks |= @as(u64, 1) << (square - 9);
    }
    return attacks;
}

pub fn kingAttacks(square: u6) u64 {
    const r = rank(square);
    const f = file(square);

    var attacks: u64 = 0;

    if (f > 0) {
        attacks |= @as(u64, 1) << (square - 1);

        if (r < 7) attacks |= @as(u64, 1) << (square + 7);
        if (r > 0) attacks |= @as(u64, 1) << (square - 9);
    }
    if (f < 7) {
        attacks |= @as(u64, 1) << (square + 1);

        if (r < 7) attacks |= @as(u64, 1) << (square + 9);
        if (r > 0) attacks |= @as(u64, 1) << (square - 7);
    }

    if (r > 0) attacks |= @as(u64, 1) << (square - 8);
    if (r < 7) attacks |= @as(u64, 1) << (square + 8);

    return attacks;
}

pub fn knightAttacks(square: u6) u64 {
    const r = rank(square);
    const f = file(square);

    var attacks: u64 = 0;

    if (r > 0) {
        if (f > 1) attacks |= @as(u64, 1) << (square - 10);
        if (f < 6) attacks |= @as(u64, 1) << (square - 6);
    }
    if (r > 1) {
        if (f > 0) attacks |= @as(u64, 1) << (square - 17);
        if (f < 7) attacks |= @as(u64, 1) << (square - 15);
    }
    if (r < 7) {
        if (f > 0) attacks |= @as(u64, 1) << (square + 15);
        if (f < 7) attacks |= @as(u64, 1) << (square + 17);
    }
    if (r < 6) {
        if (f > 1) attacks |= @as(u64, 1) << (square + 6);
        if (f < 6) attacks |= @as(u64, 1) << (square + 10);
    }

    return attacks;
}

pub fn rookAttacks(square: u6) u64 {
    var attacks: u64 = 0;

    horizontalAttacks(&attacks, square, file(square), rank(square));

    return attacks;
}

pub fn bishopAttacks(square: u6) u64 {
    var attacks: u64 = 0;

    diagonalAttacks(&attacks, square, file(square), rank(square));

    return attacks;
}

pub fn queenAttacks(square: u6) u64 {
    var attacks: u64 = 0;

    diagonalAttacks(&attacks, square, file(square), rank(square));
    horizontalAttacks(&attacks, square, file(square), rank(square));

    return attacks;
}
