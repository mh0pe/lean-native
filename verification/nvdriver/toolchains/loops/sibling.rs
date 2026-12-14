#![no_std]

// Both search loops have an early return. Enter the second only if the
// first search exhausted its input. The two success values must differ.
pub fn search(mut a: u32, mut b: u32) -> u32 {
    while a > 0 {
        if a == 3 { return 11 }
        a -= 1;
    }
    while b > 0 {
        if b == 5 { return 22 }
        b -= 1;
    }
    33
}

pub fn check_search() {
    if search(4, 6) != 11 { panic!() }
    if search(2, 6) != 22 { panic!() }
    if search(2, 4) != 33 { panic!() }
    if search(0, 0) != 33 { panic!() }
}
