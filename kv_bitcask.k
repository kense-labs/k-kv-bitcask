namespace kv_bitcask;

import std;
import .internal.kv_bitcask_core;

struct Bitcask {
    cap:        i64      = 16,
    log_len:    i64      = 0,
    log_key:    i64[32]  = [0; 32],
    log_val:    i64[32]  = [0; 32],
    log_tomb:   bool[32] = [false; 32],
    keydir_off: i64[16]  = [-1; 16],
}

struct AppendResult {
    ok:         bool = false,
    rc:         i64  = 0,
    offset:     i64  = -1,
    live_value: i64  = 0,
}

inline fn bitcask_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid key id"; }
    return "active log segment full";
}

inline fn append_value(store: Bitcask&, key: i64, val: i64, tombstone: bool) -> AppendResult {
    if key <= 0 || key >= 16 {
        return AppendResult { ok: false, rc: 1, offset: -1, live_value: 0 };
    }
    if store.log_len >= store.cap {
        return AppendResult { ok: false, rc: 2, offset: -1, live_value: 0 };
    }
    let off = store.log_len;
    store.log_key[(off) & 31] = key;
    store.log_val[(off) & 31] = if tombstone { 0 } else { val };
    store.log_tomb[(off) & 31] = tombstone;
    store.log_len = off + 1;
    store.keydir_off[(key) & 15] = off;
    return AppendResult { ok: true, rc: 0, offset: off, live_value: store.log_val[(off) & 31] };
}

inline fn lookup_live(store: Bitcask&, key: i64) -> i64 {
    if key <= 0 || key >= 16 { return -1; }
    let off = store.keydir_off[key];
    if off < 0 || !kv_bitcask_core::is_live(off, store.log_tomb[(off) & 31]) { return -1; }
    return store.log_val[(off) & 31];
}
