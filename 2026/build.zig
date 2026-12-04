const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    addDay(b, "day01", "src/day01.zig", target, optimize);
    addDay(b, "day02", "src/day02.zig", target, optimize);
    addDay(b, "day03", "src/day03.zig", target, optimize);
    addDay(b, "day04", "src/day04.zig", target, optimize);
}

fn addDay(
    b: *std.Build,
    comptime name: []const u8,
    source: []const u8,
    target: std.Build.ResolvedTarget,
    optimize: std.builtin.OptimizeMode,
) void {
    const exe = b.addExecutable(.{
        .name = name,
        .root_module = b.createModule(.{
            .root_source_file = b.path(source),
            .target = target,
            .optimize = optimize,
        }),
    });

    const run_exe = b.addRunArtifact(exe);
    const run_step = b.step("run-" ++ name, "Build and run " ++ name);
    run_step.dependOn(&run_exe.step);

    const build_step = b.step(name, "Build " ++ name);
    build_step.dependOn(&exe.step);

    const tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path(source),
            .target = target,
            .optimize = optimize,
        }),
    });
    const run_tests = b.addRunArtifact(tests);
    run_tests.stdio = .inherit;

    const test_step = b.step("test-" ++ name, "Build and run tests for " ++ name);
    test_step.dependOn(&run_tests.step);
}
