#![no_std]

pub fn mixed(mut n: u32, mut k: u32, selector: u8) -> u32 {
    'outer: while n != 0 {
        n -= 1;
        while k != 0 {
            k -= 1;
            match selector {
                0 => break 'outer,
                1 => continue 'outer,
                2 => return k,
                _ => break,
            }
        }
        k = 4;
    }
    n
}

pub fn two_levels(mut i: u32, mut j: u32, mut k: u32) -> u32 {
    'outer: while i > 0 {
        i -= 1;
        while j > 0 {
            j -= 1;
            while k > 0 {
                k -= 1;
                if k == 1 { continue 'outer }
                if k == 0 { break 'outer }
            }
            k = 3;
        }
        j = 2;
    }
    j
}

pub fn inner_return(mut i: u32, mut j: u32) -> u32 {
    while i > 0 {
        i -= 1;
        while j > 0 {
            if j == 3 { return i }
            j -= 1;
        }
    }
    j
}

pub fn fn_item(bytes: Option<[u8; 2]>) -> Option<u16> {
    bytes.map(u16::from_le_bytes)
}

fn require(ok: bool) {
    if !ok { panic!() }
}

pub fn check_routes() {
    require(mixed(5, 3, 0) == 4);
    require(mixed(5, 3, 1) == 0);
    require(mixed(5, 3, 2) == 2);
    require(mixed(5, 3, 3) == 0);
    require(two_levels(3, 5, 2) == 3);
    require(two_levels(1, 5, 2) == 4);
    require(two_levels(1, 5, 1) == 4);
    require(inner_return(5, 4) == 4);
    require(inner_return(5, 2) == 0);
}
