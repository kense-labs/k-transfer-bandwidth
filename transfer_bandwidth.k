namespace transfer_bandwidth;
import std;
import .internal.transfer_bandwidth_core;

struct BandwidthShaper {
    bytes_per_ms: i64 = 100,
    burst_bytes:  i64 = 1000,
    avail:        i64 = 1000,
    last_ms:      i64 = 0,
}

struct GrantResult {
    ok:              bool = false,
    rc:              i64  = 0,
    granted_bytes:   i64  = 0,
    remaining_bytes: i64  = 0,
    wait_ms:         i64  = 0,
}

inline fn new_shaper(bytes_per_ms: i64, burst_bytes: i64, start_ms: i64) -> BandwidthShaper {
    var rate = if bytes_per_ms < 1 { 1 } else { bytes_per_ms };
    var burst = if burst_bytes < rate { rate } else { burst_bytes };
    return BandwidthShaper { bytes_per_ms: rate, burst_bytes: burst, avail: burst, last_ms: start_ms };
}

inline fn bandwidth_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_request_size"; }
    if rc == 2 { return "clock_regression"; }
    if rc == 3 { return "bandwidth_budget_exhausted"; }
    return "unknown_bandwidth_error";
}

inline fn acquire_bandwidth(shaper: BandwidthShaper&, now_ms: i64, bytes_req: i64) -> GrantResult {
    if bytes_req <= 0 || bytes_req > shaper.burst_bytes {
        return GrantResult { ok: false, rc: 1, remaining_bytes: shaper.avail, .. };
    }
    if now_ms < shaper.last_ms {
        return GrantResult { ok: false, rc: 2, remaining_bytes: shaper.avail, .. };
    }
    let elapsed = now_ms - shaper.last_ms;
    if elapsed > 0 {
        var gain = elapsed * shaper.bytes_per_ms;
        if gain > shaper.burst_bytes { gain = shaper.burst_bytes; }
        shaper.avail += gain;
        if shaper.avail > shaper.burst_bytes { shaper.avail = shaper.burst_bytes; }
        shaper.last_ms = now_ms;
    }
    if shaper.avail < bytes_req {
        let wait = transfer_bandwidth_core::ceil_div(bytes_req - shaper.avail, shaper.bytes_per_ms);
        return GrantResult { ok: false, rc: 3, granted_bytes: 0, remaining_bytes: shaper.avail, wait_ms: wait };
    }
    shaper.avail -= bytes_req;
    return GrantResult { ok: true, rc: 0, granted_bytes: bytes_req, remaining_bytes: shaper.avail, wait_ms: 0 };
}
