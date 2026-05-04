// example/integration_example.zig
const std = @import("std");
const lib = @import("libzigtopup");

pub fn main() !void {
    const input = lib.InputData{
        .pinjaman = 50_000_000,
        .angsuran = 2_000_000,
        .sisa_angsuran = 10,
        .denda = 50_000,
        .diskon = 100_000,
        .asuransi_bps = 150, // UBAH DISINI: 1.5% menjadi 150 bps
        .pajak = 25_000,
    };

    const hasil = try lib.hitungSimulasi(input);

    std.debug.print("\n=== HASIL SIMULASI TOP UP / PINJAMAN (v1.0.0) ===\n", .{});
    std.debug.print("Pinjaman Awal   : Rp {d}\n", .{input.pinjaman});
    std.debug.print("Total Angsuran  : Rp {d} ({d} x {d})\n", .{ input.angsuran * input.sisa_angsuran, input.angsuran, input.sisa_angsuran });
    std.debug.print("Asuransi (1.5%) : Rp {d}\n", .{hasil.nilai_asuransi});
    std.debug.print("Pajak           : Rp {d}\n", .{input.pajak});
    std.debug.print("Diskon          : Rp {d}\n", .{input.diskon});
    std.debug.print("Denda           : Rp {d}\n", .{input.denda});
    std.debug.print("--------------------------------------\n", .{});
    std.debug.print("TOTAL DIDAPAT   : Rp {d}\n\n", .{hasil.total_didapat});
}
