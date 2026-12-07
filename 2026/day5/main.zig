const std = @import("std");

const raw_inputs = @embedFile("input.txt");
const n = std.mem.countScalar(u8, raw_inputs, '[');
const calc = parse_calculator();

pub fn main(init: std.process.Init) !void {
    std.debug.print("{d}\n", .{try part1(init.gpa)});
}

const Calculator = struct {
    buttons: [n][]const u8,

    pub fn apply(self: *const Calculator, target: usize, value: u16) !u16 {
        if (target >= n) {
            return error.OutOfBounds;
        }
        const button = self.buttons[target];
        const stripped = button[1 .. button.len - 1]; // remove the "[]"

        switch (stripped[0]) {
            '/' => {
                const divisor = try std.fmt.parseInt(u8, stripped[1..], 10);
                return @divFloor(value, divisor);
            },
            '*' => {
                const multiplier = try std.fmt.parseInt(u8, stripped[1..], 10);
                return value * multiplier;
            },
            'o' => {
                var buf: [6]u8 = undefined;
                // takes up as many as it needs which may be <buf
                const slice = try std.fmt.bufPrint(&buf, "{o}", .{value});
                return try std.fmt.parseInt(u8, slice, 10);
            },
            'b' => {
                return value / 10;
            },
            else => {
                const num = try std.fmt.parseInt(u8, stripped[0..1], 10);

                if (stripped.len > 1) {
                    var buf: [6]u8 = undefined;
                    const slice = try std.fmt.bufPrint(&buf, "{d}", .{value});
                    std.mem.replaceScalar(u8, slice, stripped[0], stripped[3]);
                    return try std.fmt.parseInt(u8, slice, 10);
                }

                return 10 * value + num;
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

const State = struct {
    gpa: std.mem.Allocator,
    graph: std.AutoHashMap(u16, void),

    fn init(gpa: std.mem.Allocator) State {
        return .{ .gpa = gpa, .graph = .init(gpa) };
    }

    fn deinit(self: *State) void {
        self.graph.deinit();
    }
};

fn dfs(state: *State, value: u16, depth: u8) !void {
    if (depth == 3) {
        try state.graph.put(value, {});
        return;
    }

    for (calc.buttons, 0..) |_, idx| {
        const new_val = try calc.apply(idx, value);
        try dfs(state, new_val, depth + 1);
    }
}

fn part1(gpa: std.mem.Allocator) !u32 {
    var state: State = .init(gpa);
    defer state.deinit();

    try dfs(&state, 0, 0);

    var count: u32 = 0;
    var key_iter = state.graph.keyIterator();
    while (key_iter.next()) |k| {
        count += k.*;
    }

    return count;
}
