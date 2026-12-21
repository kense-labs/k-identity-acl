namespace identity_acl_core;
import std;

inline fn parse_mask(s: const u8[:]) -> i64 {
    if s.len == 0 { return -1; }
    var m: i64 = 0;
    for i in s.len {
        let c = s[i];
        if c == 82 { m |= 1; }      // 'R'
        else if c == 87 { m |= 2; } // 'W'
        else if c == 65 { m |= 4; } // 'A'
        else { return -1; }
    }
    return m;
}
