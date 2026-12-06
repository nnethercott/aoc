const std = @import("std");
const expect = std.testing.expect;

// ayo this is super nice
const puzzle = @embedFile("input.txt");
const n = std.mem.indexOfScalar(u8, puzzle, '\n').?;

pub fn main(init: std.process.Init) !void {
    _ = init;
    const grid = try process_inputs();
    std.debug.print("{any}\n", .{part1(grid)});
    std.debug.print("{any}\n", .{part2(grid)});
}

fn process_inputs() ![n][n]u8 {
    var g: [n][n]u8 = undefined;

    var it = std.mem.splitScalar(u8, puzzle, '\n');
    var idx: usize = 0;

    while (it.next()) |line| : (idx += 1) {
        if (line.len == 0) {
            break;
        }
        try expect(line.len == n);
        @memcpy(&g[idx], line);
    }

    return g;
}

fn part1(g: [n][n]u8) usize {
    var count: usize = 0;

    for (0..n) |i| {
        for (0..n) |j| {
            if (g[i][j] != '#') {
                continue;
            }
            // check all k-squares
            for (1..@min(n - j, n - i)) |k| {
                if (g[i][k + j] == '#' and g[k + i][j] == '#' and g[k + i][k + j] == '#') {
                    count += 1;
                }
            }
        }
    }

    return count;
}

fn part2(g: [n][n]u8) usize {
    var count: usize = 0;

    for (0..n) |i| {
        for (0..n) |j| {
            if (g[i][j] != '#') {
                continue;
            }

            for (1..@min(n - j, n - i)) |v| { // column offset
                const umax = @min(j, n - 1 - i - v);
                for (0..umax + 1) |u| { // row offset
                    if (g[i + u][j + v] == '#' and g[i + v][j - u] == '#' and g[i + u + v][j + v - u] == '#') {
                        count += 1;
                    }
                }
            }
        }
    }

    return count;
}
