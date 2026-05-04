const std = @import("std");
pub fn hitungPersentase(total: u64, persen: f64) !u64 {
    if (total == 0) return 0;
    const hasil_float = @as(f64, @floatFromInt(total)) * (persen / 100.0);
    if (hasil_float < 0) return error.InputInvalid;
    return @intFromFloat(hasil_float);
}
