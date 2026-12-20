import std;
import transfer_bandwidth from "..";

fn main() {
    // 01: acquire burst, throttle with exact wait_ms, then succeed after refill
    var sh = transfer_bandwidth::new_shaper(10, 100, 0);
    let r1 = transfer_bandwidth::acquire_bandwidth(sh, 0, 80);
    assert(r1.ok && r1.granted_bytes == 80 && r1.remaining_bytes == 20);
    let e1 = transfer_bandwidth::acquire_bandwidth(sh, 0, 45);
    assert(!e1.ok && e1.rc == 3 && e1.wait_ms == 3 && transfer_bandwidth::bandwidth_diagnostic(e1.rc) == "bandwidth_budget_exhausted");
    let r2 = transfer_bandwidth::acquire_bandwidth(sh, 3, 45);
    assert(r2.ok && r2.remaining_bytes == 5);

    // 02: diagnostics for oversized request and clock regression
    let e2 = transfer_bandwidth::acquire_bandwidth(sh, 3, 101);
    assert(!e2.ok && e2.rc == 1 && transfer_bandwidth::bandwidth_diagnostic(e2.rc) == "invalid_request_size");
    let e3 = transfer_bandwidth::acquire_bandwidth(sh, 2, 5);
    assert(!e3.ok && e3.rc == 2 && transfer_bandwidth::bandwidth_diagnostic(e3.rc) == "clock_regression");

    // 03: exact depletion succeeds
    let r3 = transfer_bandwidth::acquire_bandwidth(sh, 3, 5);
    assert(r3.ok && r3.remaining_bytes == 0);
    // diagnostic coverage
    assert(transfer_bandwidth::bandwidth_diagnostic(0) == "ok");
    assert(transfer_bandwidth::bandwidth_diagnostic(1) == "invalid_request_size");
    assert(transfer_bandwidth::bandwidth_diagnostic(2) == "clock_regression");
    assert(transfer_bandwidth::bandwidth_diagnostic(3) == "bandwidth_budget_exhausted");
    assert(transfer_bandwidth::bandwidth_diagnostic(99) == "unknown_bandwidth_error");
    assert(transfer_bandwidth::bandwidth_diagnostic(-1) == "unknown_bandwidth_error");
    print("E2E OK");
}
