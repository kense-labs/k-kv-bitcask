namespace kv_bitcask_core;

import std;

inline fn is_live(offset: i64, tomb: bool) -> bool {
    return offset >= 0 && !tomb;
}
