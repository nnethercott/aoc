const std = @import("std");

const raw_inputs = @embedFile("input.txt");
const n = std.mem.countScalar(u8, raw_inputs, '[');
const calc = parse_calculator();

pub fn main(init: std.process.Init) !void {
    std.debug.print("part1: {d}\n", .{try part1(init.gpa)});
    std.debug.print("part2: {d}\n", .{try part2(init.gpa)});
}

/// Part 2: the screen only fits four digits. A press whose result would
/// exceed this leaves the display unchanged (i.e. it produces nothing new).
const max_display = 9999;

const Calculator = struct {
    buttons: [n][]const u8,

    /// Math is done in u32 so intermediate results (e.g. 9999 * 9) don't
    /// overflow; callers decide what to do with out-of-range results.
    pub fn apply(self: *const Calculator, target: usize, value: u32) !u32 {
        if (target >= n) {
            return error.OutOfBounds;
        }
        const button = self.buttons[target];
        const stripped = button[1 .. button.len - 1]; // remove the "[]"

        switch (stripped[0]) {
            '/' => {
                const divisor = try std.fmt.parseInt(u32, stripped[1..], 10);
                return value / divisor;
            },
            '*' => {
                const multiplier = try std.fmt.parseInt(u32, stripped[1..], 10);
                return value * multiplier;
            },
            'o' => {
                var buf: [12]u8 = undefined;
                // takes up as many as it needs which may be <buf
                const slice = try std.fmt.bufPrint(&buf, "{o}", .{value});
                return try std.fmt.parseInt(u32, slice, 10);
            },
            'b' => {
                return value / 10;
            },
            else => {
                if (std.mem.indexOfScalar(u8, stripped, '-') != null) {
                    // [A->B]: replace every A with B
                    var buf: [12]u8 = undefined;
                    const slice = try std.fmt.bufPrint(&buf, "{d}", .{value});
                    std.mem.replaceScalar(u8, slice, stripped[0], stripped[3]);
                    return try std.fmt.parseInt(u32, slice, 10);
                }

                // [A]: append the digits of A (replaces a leading 0, which
                // 10 * 0 + A does naturally)
                const num = try std.fmt.parseInt(u32, stripped, 10);
                const place = std.math.pow(u32, 10, @intCast(stripped.len));
                return value * place + num;
            },
        }
    }
};

fn parse_calculator() Calculator {
    var buttons: [n][]const u8 = undefined;

    var it = std.mem.splitScalar(u8, raw_inputs, ' ');
    var i: usize = 0;
    while (it.next()) |some| : (i += 1) {
        if (some.len == 0) {
            break;
        }
        buttons[i] = std.mem.trim(u8, some, "\t\r\n");
    }

    return .{ .buttons = buttons };
}

fn part1(gpa: std.mem.Allocator) !u64 {
    const State = struct {
        gpa: std.mem.Allocator,
        graph: std.AutoHashMap(u32, void),

        const Self = @This();

        fn init(g: std.mem.Allocator) Self {
            return .{ .gpa = g, .graph = .init(g) };
        }

        fn deinit(self: *Self) void {
            self.graph.deinit();
        }
    };

    const dfs = struct {
        fn run(state: *State, value: u32, depth: u8) !void {
            if (depth == 3) {
                try state.graph.put(value, {});
                return;
            }

            for (calc.buttons, 0..) |_, idx| {
                const new_val = try calc.apply(idx, value);
                try run(state, new_val, depth + 1);
            }
        }
    };

    var state: State = .init(gpa);
    defer state.deinit();

    try dfs.run(&state, 0, 0);

    var count: u64 = 0;
    var key_iter = state.graph.keyIterator();
    while (key_iter.next()) |k| {
        count += k.*;
    }

    return count;
}

fn part2(gpa: std.mem.Allocator) !u64 {
    const State = struct {
        gpa: std.mem.Allocator,
        res: std.AutoHashMap(u32, void),

        const Self = @This();

        fn init(g: std.mem.Allocator) Self {
            return .{ .gpa = g, .res = .init(g) };
        }

        fn deinit(self: *Self) void {
            self.res.deinit();
        }
    };

    const dfs = struct {
        fn run(state: *State, value: u32) !void {
            if (state.res.contains(value)) {
                return;
            }
            try state.res.put(value, {});

            for (calc.buttons, 0..) |_, idx| {
                const new_val = try calc.apply(idx, value);
                if (new_val > max_display) {
                    continue;
                }
                try run(state, new_val);
            }
        }
    };

    var state: State = .init(gpa);
    defer state.deinit();

    try dfs.run(&state, 0);

    var count: u64 = 0;
    var key_iter = state.res.keyIterator();
    while (key_iter.next()) |k| {
        count += k.*;
    }

    return count;
}
