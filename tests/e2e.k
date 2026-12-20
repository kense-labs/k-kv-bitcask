import std;
import kv_bitcask from "..";

fn main() {
    var bc = kv_bitcask::Bitcask { cap: 4, .. };
    let r1 = kv_bitcask::append_value(bc, 1, 100, false);
    let r2 = kv_bitcask::append_value(bc, 1, 250, false);
    assert(r1.ok && r2.ok && r2.offset == 1 && kv_bitcask::lookup_live(bc, 1) == 250);
    let d1 = kv_bitcask::append_value(bc, 1, 0, true);
    assert(d1.ok && kv_bitcask::lookup_live(bc, 1) == -1);

    let bad = kv_bitcask::append_value(bc, 0, 1, false);
    assert(!bad.ok && bad.rc == 1 && bc.log_len == 3);
    assert(kv_bitcask::bitcask_diagnostic(bad.rc) == "invalid key id");
    print("E2E OK");
}
