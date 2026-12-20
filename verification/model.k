import std;
import transfer_bandwidth from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let avails = [0, 20, 50];
    let dt_ms = [0, 2, 5];
    let reqs = [10, 40, 50, 101];
    for ai in 3 {
        for di in 3 {
            for ri in 4 {
                var sh = transfer_bandwidth::new_shaper(10, 100, 10);
                sh.avail = avails[ai];
                let refilled = if avails[ai] + dt_ms[di] * 10 > 100 { 100 } else { avails[ai] + dt_ms[di] * 10 };
                let r = transfer_bandwidth::acquire_bandwidth(sh, 10 + dt_ms[di], reqs[ri]);
                let exp = reqs[ri] <= 100 && refilled >= reqs[ri];
                let post = if exp {
                    r.rc == 0 && r.granted_bytes == reqs[ri] && sh.avail == refilled - reqs[ri]
                } else if reqs[ri] > 100 {
                    r.rc == 1
                } else {
                    r.rc == 3 && r.wait_ms == (reqs[ri] - refilled + 9) / 10 && sh.avail == refilled
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
