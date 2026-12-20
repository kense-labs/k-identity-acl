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
    // diagnostic coverage
    assert(identity_acl::acl_diagnostic(0) == "ok");
    assert(identity_acl::acl_diagnostic(1) == "invalid_principal_or_mask");
    assert(identity_acl::acl_diagnostic(2) == "malformed_acl_entry");
    assert(identity_acl::acl_diagnostic(3) == "explicit_deny_matched");
    assert(identity_acl::acl_diagnostic(4) == "missing_required_grant");
    assert(identity_acl::acl_diagnostic(99) == "unknown_acl_error");
    assert(identity_acl::acl_diagnostic(-1) == "unknown_acl_error");
    // edge coverage
    let e4 = identity_acl::check_grant("X:a:R", "alice", "R");
    assert(!e4.ok && e4.rc == 2 && identity_acl::acl_diagnostic(e4.rc) == "malformed_acl_entry");
    let e5 = identity_acl::check_grant("A:alice", "alice", "R");
    assert(!e5.ok && e5.rc == 2);
    let e6 = identity_acl::check_grant("A:alice:Z", "alice", "R");
    assert(!e6.ok && e6.rc == 2);
    print("E2E OK");
}
