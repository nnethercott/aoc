const std = @import("std");

/// goal is to find the 3 most common entries in a list and multiply them together
pub fn main(init: std.process.Init) !void {
    var inputs = try read_inputs("input.txt", init.io, init.gpa);
    defer inputs.deinit(init.gpa);

    const part1 = try naive_solution(inputs.items, init.gpa, cmp.lessThanFn);
    std.debug.print("{}\n", .{part1});
    const part2 = try naive_solution(inputs.items, init.gpa, cmp.greaterThanFn);
    std.debug.print("{}\n", .{part2});
}

const KV = struct { i32, i32 };

// hack : zig doesn't allow anonymous functions
const cmp = struct {
    fn lessThanFn(_: void, lhs: KV, rhs: KV) bool {
        return lhs[1] > rhs[1];
    }
    fn greaterThanFn(_: void, lhs: KV, rhs: KV) bool {
        return lhs[1] < rhs[1];
    }
};

// NOTE: in theory we'd read and do hashmap stuff at the same time instead of 2 pass
fn read_inputs(path: []const u8, io: std.Io, allocator: std.mem.Allocator) !std.ArrayList(i32) {
    const file = try std.Io.Dir.cwd().openFile(io, path, .{ .mode = .read_only });
    const stat = try file.stat(io);

    const buf = try allocator.alloc(u8, stat.size);
    defer allocator.free(buf);

    _ = try file.readPositionalAll(io, buf, 0);

    var outputs: std.ArrayListUnmanaged(i32) = .empty;

    var it = std.mem.splitScalar(u8, buf, '\n');
    while (it.next()) |line| {
        if (line.len == 0) {
            break;
        }
        const num = try std.fmt.parseInt(i32, line, 10);
        try outputs.append(allocator, num);
    }

    return outputs;
}

fn naive_solution(nums: []i32, allocator: std.mem.Allocator, f: fn (void, KV, KV) bool) !i32 {
    // note: don't think binaryheap exists natively in zig
    var map = std.AutoHashMap(i32, i32).init(allocator);
    defer map.deinit();

    for (nums) |key| {
        const old = map.get(key) orelse 0;
        try map.put(key, old + 1);
    }
    var flattened = try allocator.alloc(KV, map.count());
    defer allocator.free(flattened);

    var it = map.iterator();
    var offset: usize = 0;

    while (it.next()) |entry| {
        flattened[offset] = KV{ entry.key_ptr.*, entry.value_ptr.* };
        offset += 1;
    }

    std.mem.sort(
        KV,
        flattened,
        {},
        f,
    );

    // std.debug.print("{any}", .{flattened[0..4]});

    return flattened[0][0] * flattened[1][0] * flattened[2][0];
}
