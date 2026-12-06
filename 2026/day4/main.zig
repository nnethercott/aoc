const std = @import("std");

const raw_input = @embedFile("input.txt");

// this is kinda wild
const input_len = blk: {
    @setEvalBranchQuota(100000);
    break :blk std.mem.countScalar(u8, raw_input, '\n');
};

pub fn main(init: std.process.Init) !void {
    std.debug.print("{}\n", .{try part1(init.gpa)});
    std.debug.print("{}\n", .{try part2(init.gpa)});
}

fn read_inputs() [input_len][]const u8 {
    var output: [input_len][]const u8 = undefined;

    var it = std.mem.splitScalar(u8, raw_input, '\n');
    var idx: usize = 0;
    while (it.next()) |line| : (idx += 1) {
        if (line.len == 0) {
            continue;
        }
        output[idx] = line;
    }

    return output;
}

fn process_receipt(line: []const u8, gpa: std.mem.Allocator) !u64 {
    // apparently the trick is that pat[i%n] == target[i]
    for (1..line.len + 1) |n| {
        var template = try gpa.alloc(u8, n);
        defer gpa.free(template);
        @memset(template, '?');

        var good = true;

        for (line, 0..) |char, i| {
            if (char == '?') {
                continue;
            }

            const idx = i % n;

            if (template[idx] == '?') {
                template[idx] = char;
            } else if (template[idx] != char) {
                good = false;
                break;
            }
        }

        if (good) {
            return n;
        }
    }
    return line.len;
}

fn part1(gpa: std.mem.Allocator) !u64 {
    var count: u64 = 0;
    for (read_inputs()) |entry| {
        count += try process_receipt(entry, gpa);
    }
    return count;
}

fn part2(gpa: std.mem.Allocator) !u64 {
    const all = read_inputs();
    const joined = try std.mem.join(gpa, &[_]u8{}, all[0..]);
    defer gpa.free(joined);
    return try process_receipt(joined, gpa);
}
