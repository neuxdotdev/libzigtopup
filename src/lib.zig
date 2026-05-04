const std = @import("std");
const err = @import("error.zig");
pub const InputData = struct {
    pinjaman: u64,
    angsuran: u64,
    sisa_angsuran: u64,
    denda: u64,
    diskon: u64,
    asuransi_bps: u64,
    pajak: u64,
};
pub const HasilSimulasi = struct {
    nilai_asuransi: u64,
    total_didapat: u64,
};
fn hitungAsuransi(pinjaman: u64, bps: u64) !u64 {
    if (bps == 0) return 0;
    const temp = std.math.mul(u64, pinjaman, bps) catch {
        return err.SimulasiError.Overflow;
    };
    return std.math.divFloor(u64, temp, 10_000) catch {
        return err.SimulasiError.Overflow;
    };
}
pub fn hitungSimulasi(input: InputData) !HasilSimulasi {
    const nilai_asuransi = try hitungAsuransi(input.pinjaman, input.asuransi_bps);
    const total_angsuran = std.math.mul(u64, input.angsuran, input.sisa_angsuran) catch {
        return err.SimulasiError.Overflow;
    };
    const sisa_pinjaman = std.math.sub(u64, input.pinjaman, total_angsuran) catch {
        return err.SimulasiError.InputInvalid;
    };
    const setelah_asuransi = std.math.sub(u64, sisa_pinjaman, nilai_asuransi) catch {
        return err.SimulasiError.InputInvalid;
    };
    const setelah_pajak = std.math.sub(u64, setelah_asuransi, input.pajak) catch {
        return err.SimulasiError.InputInvalid;
    };
    const tambah_diskon = std.math.add(u64, setelah_pajak, input.diskon) catch {
        return err.SimulasiError.Overflow;
    };
    const total_final = std.math.sub(u64, tambah_diskon, input.denda) catch {
        return err.SimulasiError.InputInvalid;
    };
    return HasilSimulasi{
        .nilai_asuransi = nilai_asuransi,
        .total_didapat = total_final,
    };
}
test "simulasi normal case" {
    const input = InputData{
        .pinjaman = 50_000_000,
        .angsuran = 2_000_000,
        .sisa_angsuran = 10,
        .denda = 50_000,
        .diskon = 100_000,
        .asuransi_bps = 150,
        .pajak = 25_000,
    };
    const hasil = try hitungSimulasi(input);
    try std.testing.expectEqual(@as(u64, 750_000), hasil.nilai_asuransi);
    try std.testing.expectEqual(@as(u64, 29_275_000), hasil.total_didapat);
}
test "error: denda terlalu besar" {
    const input = InputData{
        .pinjaman = 1_000_000,
        .angsuran = 1_000_000,
        .sisa_angsuran = 1,
        .denda = 2_000_000,
        .diskon = 0,
        .asuransi_bps = 0,
        .pajak = 0,
    };
    try std.testing.expectError(err.SimulasiError.InputInvalid, hitungSimulasi(input));
}
test "error: overflow angsuran" {
    const input = InputData{
        .pinjaman = 100,
        .angsuran = std.math.maxInt(u64),
        .sisa_angsuran = 2,
        .denda = 0,
        .diskon = 0,
        .asuransi_bps = 0,
        .pajak = 0,
    };
    try std.testing.expectError(err.SimulasiError.Overflow, hitungSimulasi(input));
}
