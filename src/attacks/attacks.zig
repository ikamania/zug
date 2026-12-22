const ONE: u64 = 1;

fn bit(square: u6) u64 {
    return ONE << square;
}

fn file(square: u6) usize {
    return square % 8;
}

fn rank(square: u6) usize {
    return square / 8;
}

fn horizontalAttacks(square: u6, occupancy: u64) u64 {
    var attacks: u64 = 0;

    const f = file(square);
    const r = rank(square);

    for (1..8) |i| {
        if (f + i >= 8) break;

        const target = square + @as(u6, @intCast(i));
        attacks |= bit(target);

        if ((occupancy & bit(target)) != 0) break;
    }

    for (1..8) |i| {
        if (f < i) break;

        const target = square - @as(u6, @intCast(i));
        attacks |= bit(target);

        if ((occupancy & bit(target)) != 0) break;
    }

    for (1..8) |i| {
        if (r + i >= 8) break;

        const target = square + @as(u6, @intCast(8 * i));
        attacks |= bit(target);

        if ((occupancy & bit(target)) != 0) break;
    }

    for (1..8) |i| {
        if (r < i) break;

        const target = square - @as(u6, @intCast(8 * i));
        attacks |= bit(target);

        if ((occupancy & bit(target)) != 0) break;
    }
    return attacks;
}

fn diagonalAttacks(square: u6, occupancy: u64) u64 {
    var attacks: u64 = 0;

    const f = file(square);
    const r = rank(square);

    for (1..8) |i| {
        if (f + i >= 8 or r + i >= 8) break;

        const target = square + @as(u6, @intCast(9 * i));
        attacks |= bit(target);

        if ((occupancy & bit(target)) != 0) break;
    }

    for (1..8) |i| {
        if (f < i or r + i >= 8) break;

        const target = square + @as(u6, @intCast(7 * i));
        attacks |= bit(target);

        if ((occupancy & bit(target)) != 0) break;
    }

    for (1..8) |i| {
        if (f + i >= 8 or r < i) break;

        const target = square - @as(u6, @intCast(7 * i));
        attacks |= bit(target);

        if ((occupancy & bit(target)) != 0) break;
    }

    for (1..8) |i| {
        if (f < i or r < i) break;

        const target = square - @as(u6, @intCast(9 * i));
        attacks |= bit(target);

        if ((occupancy & bit(target)) != 0) break;
    }
    return attacks;
}

pub fn pawnAttacks(square: u6, is_white: bool) u64 {
    const r = rank(square);
    const f = file(square);

    var attacks: u64 = 0;

    if (is_white) {
        if (f > 0 and r < 7)
            attacks |= ONE << (square + 7);

        if (f < 7 and r < 7)
            attacks |= ONE << (square + 9);
    } else {
        if (f > 0 and r > 0)
            attacks |= ONE << (square - 9);

        if (f < 7 and r > 0)
            attacks |= ONE << (square - 7);
    }
    return attacks;
}

pub fn kingAttacks(square: u6) u64 {
    const r = rank(square);
    const f = file(square);

    var attacks: u64 = 0;

    if (f > 0) {
        attacks |= ONE << (square - 1);

        if (r < 7) attacks |= ONE << (square + 7);
        if (r > 0) attacks |= ONE << (square - 9);
    }
    if (f < 7) {
        attacks |= ONE << (square + 1);

        if (r < 7) attacks |= ONE << (square + 9);
        if (r > 0) attacks |= ONE << (square - 7);
    }

    if (r > 0) attacks |= ONE << (square - 8);
    if (r < 7) attacks |= ONE << (square + 8);

    return attacks;
}

pub fn knightAttacks(square: u6) u64 {
    const r = rank(square);
    const f = file(square);

    var attacks: u64 = 0;

    if (r > 0) {
        if (f > 1) attacks |= ONE << (square - 10);
        if (f < 6) attacks |= ONE << (square - 6);
    }
    if (r > 1) {
        if (f > 0) attacks |= ONE << (square - 17);
        if (f < 7) attacks |= ONE << (square - 15);
    }
    if (r < 6) {
        if (f > 0) attacks |= ONE << (square + 15);
        if (f < 7) attacks |= ONE << (square + 17);
    }
    if (r < 7) {
        if (f > 1) attacks |= ONE << (square + 6);
        if (f < 6) attacks |= ONE << (square + 10);
    }

    return attacks;
}

pub fn rookAttacks(square: u6, occupancy: u64) u64 {
    return horizontalAttacks(square, occupancy);
}

pub fn bishopAttacks(square: u6, occupancy: u64) u64 {
    return diagonalAttacks(square, occupancy);
}

pub fn queenAttacks(square: u6, occupancy: u64) u64 {
    return horizontalAttacks(square, occupancy) | diagonalAttacks(square, occupancy);
}
