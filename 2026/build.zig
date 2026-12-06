const std = @import("std");
const Io = std.Io;
const fs = std.fs;

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{ .preferred_optimize_mode = .fast });

    // must open the dir before iterating
    const cwd = try Io.Dir.cwd().openDir(b.graph.io, "./", .{ .iterate = true });
    defer cwd.close(b.graph.io);

    var walk = try cwd.walk(b.allocator);
    defer walk.deinit();

    while (try walk.next(b.graph.io)) |entry| {
        switch (entry.kind) {
            .file => {
                if (std.mem.eql(u8, entry.basename, "main.zig")) {
                    // each file lives in dayX/main.zig
                    try add_day_to_build_graph(b, entry, target, optimize);
                }
            },
            else => continue,
        }
    }
}

fn add_day_to_build_graph(
    b: *std.Build,
    entry: Io.Dir.Walker.Entry,
    target: std.Build.ResolvedTarget,
    optimize: std.lang.Optimize,
) !void {
    // "/foo/bar/baz/main.zig" -> "baz"
    const dir = fs.path.dirname(entry.path) orelse unreachable;
    const day = fs.path.basename(dir);

    const exec = b.addExecutable(.{
        .name = day,
        .root_module = b.createModule(.{
            .root_source_file = b.path(entry.path),
            .target = target,
            .optimize = optimize,
        }),
    });

    b.installArtifact(exec);

    const exec_step = b.addRunArtifact(exec);
    exec_step.setCwd(b.path(dir));

    const run_step = b.step(day, b.fmt("run solution for {s}", .{day}));
    run_step.dependOn(&exec_step.step);
}
