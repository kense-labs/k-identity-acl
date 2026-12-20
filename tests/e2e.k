import std;
import identity_acl from "..";

fn main() {
    let acl = "A:*:R\nA:alice:RW\nD:alice:W\nA:root:RWA";
    // 01: alice can read, root can write+admin
    let r1 = identity_acl::check_grant(acl, "alice", "R");
    assert(r1.ok && r1.allowed && r1.effective_mask == 1);
    let r2 = identity_acl::check_grant(acl, "root", "WA");
    assert(r2.ok && r2.allowed);

    // 02: diagnostics for explicit deny override, missing grant, unknown principal
    let e1 = identity_acl::check_grant(acl, "alice", "W");
    assert(!e1.ok && !e1.allowed && e1.rc == 3 && identity_acl::acl_diagnostic(e1.rc) == "explicit_deny_matched");
    let e2 = identity_acl::check_grant(acl, "bob", "W");
    assert(!e2.ok && e2.rc == 4 && identity_acl::acl_diagnostic(e2.rc) == "missing_required_grant");
    let e3 = identity_acl::check_grant(acl, "", "R");
    assert(!e3.ok && e3.rc == 1 && identity_acl::acl_diagnostic(e3.rc) == "invalid_principal_or_mask");

    // 03: bob gets wildcard read
    let r3 = identity_acl::check_grant(acl, "bob", "R");
    assert(r3.ok && r3.allowed);
    print("E2E OK");
}
