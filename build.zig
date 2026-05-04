const std = @import("std");
pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const lib_mod = b.addModule("libzigtopup", .{
        .root_source_file = b.path("src/lib.zig"),
        .target = target,
        .optimize = optimize,
    });
    const lib_tests = b.addTest(.{
        .root_module = lib_mod,
    });
    const run_lib_tests = b.addRunArtifact(lib_tests);
    const test_step = b.step("test", "Run library tests");
    test_step.dependOn(&run_lib_tests.step);
    const format_step = b.step("format", "Format source code");
    const format_cmd = b.addFmt(.{
        .paths = &.{ "src/", "example/", "build.zig" },
        .check = false,
    });
    format_step.dependOn(&format_cmd.step);
    const example_mod = b.createModule(.{
        .root_source_file = b.path("example/integration_example.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "libzigtopup", .module = lib_mod },
        },
    });
    const example_exe = b.addExecutable(.{
        .name = "example_app",
        .root_module = example_mod,
    });
    b.installArtifact(example_exe);
    const run_example_step = b.step("run-example", "Run the integration example");
    const run_example_cmd = b.addRunArtifact(example_exe);
    run_example_step.dependOn(&run_example_cmd.step);
}
