pub const BitBoard = u64;

pub fn setBit(bb: *BitBoard, index: u6) void {
    bb.* |= (@as(u64, 1) << index);
}

pub fn clearBit(bb: *BitBoard, index: u6) void {
    bb.* &= ~(@as(u64, 1) << index);
}

pub fn getBit(bb: *BitBoard, index: u6) bool {
    return ((bb.* >> index) & 1) == 1;
}
