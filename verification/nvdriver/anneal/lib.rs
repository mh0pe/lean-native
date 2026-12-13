pub const fn expected_output(seed: u32, index: u32) -> u32 {
    seed ^ index.wrapping_mul(0x9e37_79b9)
}
