const std = @import("std");

const raw_inputs = @embedFile("input.txt");
const n = std.mem.countScalar(u8, raw_inputs, ' ') + 1;

pub fn main(init: std.process.Init) !void {
    _ = init;
}

const Calculator = struct {
    buttons: [n][]const u8,

    pub fn apply(self: *const Calculator, target: usize, value: u16) error{OutOfBounds}!u16 {
        if (target >= n) {
            return error.OutOfBounds;
        }
        const button = self.buttons[target];
        const stripped = button[1..button.len-1]; // remove the "[]"

        _ = std.fmt.parseInt(u8, stripped, 10) catch |err|{
            switch (err) {
                .InvalidCharacter => {},
                else => {},
            }
        };
    }
};

const State = struct {
    gpa: std.mem.Allocator,
    graph: std.StringHashMap(u16),
};

fn dfs(state: *State) !void {}
