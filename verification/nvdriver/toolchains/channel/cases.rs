// Compile as a sibling of the pinned, unchanged channels.rs.
#![allow(dead_code)]
mod channels;
use channels::{EncodeError, GpEntry, HostFormat};

fn main() {
    let page = 1u64 << 40;
    let cases = [
        ("unaligned", 1, 0, 3, 4, false),
        ("unaligned_size", 0, 0, 4096, 6, true),
        ("empty", 0, 0, 4096, 0, false),
        ("too_long", 1, 0, 4096, 0x800000, false),
        ("wraps", 1, 0, u64::MAX - 3, 8, true),
        ("crosses_window", 0, 0, page - 4, 8, true),
        ("bad_base", 2, page + 1, page, 4, true),
        ("wrong_segment", 2, 2 * page, page, 4, false),
        ("crosses_segment", 2, page, 2 * page - 4, 8, true),
        ("turing", 1, 0, 4096, 4, false),
        ("maxwell", 0, 0, 4096, 4, true),
        ("max_count", 1, 0, 0, 0x7ffffc, true),
        ("last_word", 1, 0, page - 4, 4, false),
        ("hopper", 2, 7 * page, 7 * page + 0x8012345678, 0x400, true),
        ("last_address", 2, u64::MAX - page + 1, u64::MAX - 3, 4, true),
    ];
    let mut covered = [false; 5];
    for (name, fmt, base, address, bytes, wait) in cases {
        let host = match fmt {
            0 => HostFormat::MaxwellKernel,
            1 => HostFormat::Turing,
            2 => HostFormat::Hopper { segment_base: base },
            _ => unreachable!(),
        };
        let expected = match GpEntry::encode(host, address, bytes, wait) {
            Ok(entry) => format!("entry {:#x}", entry.0),
            Err(e) => {
                let i = match e {
                    EncodeError::Unaligned => 0,
                    EncodeError::Empty => 1,
                    EncodeError::LengthOverflow => 2,
                    EncodeError::AddressOverflow => 3,
                    EncodeError::SegmentMismatch => 4,
                };
                covered[i] = true;
                format!("failure {i}")
            }
        };
        println!("theorem {name} : encodes {fmt} {base} {address} {bytes} {wait} ({expected}) := by rfl");
        println!("#print axioms {name}");
    }
    assert!(covered.into_iter().all(|seen| seen));
}
