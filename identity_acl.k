namespace identity_acl;
import std;
import .internal.identity_acl_core;

struct AclDecision {
    ok:             bool = false,
    rc:             i64  = 0,
    allowed:        bool = false,
    effective_mask: i64  = 0,
}

inline fn acl_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_principal_or_mask"; }
    if rc == 2 { return "malformed_acl_entry"; }
    if rc == 3 { return "explicit_deny_matched"; }
    if rc == 4 { return "missing_required_grant"; }
    return "unknown_acl_error";
}

// ACL lines: "A:principal:RW" (allow) or "D:principal:W" (deny)
inline fn check_grant(acl_doc: const u8[:], principal: const u8[:], want_perms: const u8[:]) -> AclDecision {
    let want_mask = identity_acl_core::parse_mask(want_perms);
    if principal.len == 0 || want_mask <= 0 {
        return AclDecision { ok: false, rc: 1, allowed: false, .. };
    }
    var allow_mask: i64 = 0;
    var deny_mask:  i64 = 0;
    var start:      i64 = 0;
    for i in 0..acl_doc.len + 1 {
        if i == acl_doc.len || acl_doc[i] == 10 {
            if i > start {
                let line = acl_doc[start..i];
                if line.len < 5 || (line[0] != 65 && line[0] != 68) || line[1] != 58 {
                    return AclDecision { ok: false, rc: 2, allowed: false, .. };
                }
                var c2: i64 = -1;
                for j in 2..line.len { if line[j] == 58 { c2 = j; break; } }
                if c2 <= 2 || c2 + 1 >= line.len {
                    return AclDecision { ok: false, rc: 2, allowed: false, .. };
                }
                let p = line[2..c2];
                let m = identity_acl_core::parse_mask(line[c2 + 1..]);
                if m < 0 {
                    return AclDecision { ok: false, rc: 2, allowed: false, .. };
                }
                if p == principal || p == "*" {
                    if line[0] == 65 { allow_mask |= m; } else { deny_mask |= m; }
                }
            }
            start = i + 1;
        }
    }
    if (deny_mask & want_mask) != 0 {
        return AclDecision { ok: false, rc: 3, allowed: false, effective_mask: allow_mask & ~deny_mask };
    }
    let eff = allow_mask & ~deny_mask;
    if (eff & want_mask) != want_mask {
        return AclDecision { ok: false, rc: 4, allowed: false, effective_mask: eff };
    }
    return AclDecision { ok: true, rc: 0, allowed: true, effective_mask: eff };
}
