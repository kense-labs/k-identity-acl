import std;
import identity_acl from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let acl = "A:*:R\nA:alice:RW\nD:alice:W\nA:admin:RWA";
    let users = ["alice", "bob", "admin", ""];
    let perms = ["R", "W", "RW", "A", "X"];
    for ui in 4 {
        for pi in 5 {
            let r = identity_acl::check_grant(acl, users[ui], perms[pi]);
            let exp = ui < 3 && pi < 4 && (
                (ui == 2) ||
                (pi == 0)
            );
            let post = if exp { r.rc == 0 && r.allowed } else { r.rc != 0 && !r.allowed };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
