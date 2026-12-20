import std;
import kv_bitcask from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for cap in 1..4 {
        for pre in 0..3 {
            for k in 0..3 {
                for tb in 0..2 {
                    var bc = kv_bitcask::Bitcask { cap: cap, .. };
                    var used: i64 = 0;
                    for j in 0..pre {
                        if used < cap {
                            kv_bitcask::append_value(bc, 1, 10 + j, false);
                            used += 1;
                        }
                    }
                    let exp = k > 0 && used < cap;
                    let r = kv_bitcask::append_value(bc, k, 99, tb == 1);
                    let post = if exp {
                        r.rc == 0 && r.offset == used && bc.log_len == used + 1 &&
                        kv_bitcask::lookup_live(bc, k) == (if tb == 1 { -1 } else { 99 })
                    } else {
                        r.rc > 0 && bc.log_len == used
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
