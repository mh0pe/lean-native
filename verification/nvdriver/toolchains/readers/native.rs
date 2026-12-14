// Use the checked readers from the unmodified pinned nvdriver module.
#![allow(dead_code)]
mod le;

fn main() {
    let data = [0x80, 0x23, 0x00, 0xff, 0x88, 0x77, 0xee, 0xdd, 0xcc, 0x65];
    let mut count = 0;
    for n in 0..=data.len() {
        let xs = &data[..n];
        for off in [0, 1, 2, n, n + 1, usize::MAX] {
            for (width, value) in [
                (16, le::get::u16(xs, off).map(u64::from)),
                (32, le::get::u32(xs, off).map(u64::from)),
                (64, le::get::u64(xs, off)),
            ] {
                let want = value.map_or_else(|| "none".into(), |v| format!("(some {v})"));
                println!("example : le.get.u{width} {xs:?} {off} = ok {want} := by rfl");
                count += 1;
            }
        }
    }
    assert_eq!(count, 198);
}
