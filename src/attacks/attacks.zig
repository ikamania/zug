fn bit(square: u6) u64 {
    return @as(u64, 1) << square;
}

pub fn file(square: u6) usize {
    return square % 8;
}

pub fn rank(square: u6) usize {
    return square / 8;
}

// pub fn pawnAttacks(square: u6) u64 {}
//
// pub fn kingAttacks(square: u6) u64 {}
//
// pub fn knightAttacks(square: u6) u64 {}
//
// pub fn rookAttacks(square: u6) u64 {}
//
// pub fn bishopAttacks(square: u6) u64 {}
//
// pub fn queenAttacks(square: u6) u64 {}
