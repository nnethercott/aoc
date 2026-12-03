const std = @import("std");
const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    // gross handling of inputs
    const buf = try init.gpa.alloc(u8, 4096);
    defer init.gpa.free(buf);
    try read_input("input.txt", init.io, buf);

    const nl = std.mem.findScalar(u8, buf, '\n') orelse buf.len;
    const inputs = buf[0..nl];

    std.debug.print("{}\n", .{part1(inputs)});
    std.debug.print("{}\n", .{part2(inputs)});
}

const Waypoint = enum(u3) {
    red,
    orange,
    yellow,
    green,
    blue,
    violet,
};

fn waypoint_from_char(char: u8) ?Waypoint {
    switch (char) {
        'r' => return .red,
        'o' => return .orange,
        'y' => return .yellow,
        'g' => return .green,
        'b' => return .blue,
        'v' => return .violet,
        else => return null,
    }
}

const State = struct {
    waypoint: Waypoint,

    fn move(self: *State, to: Waypoint) u16 {
        const w = @backingInt(self.waypoint);
        const t = @backingInt(to);

        // update state
        self.waypoint = to;

        if (t > w) {
            return @intCast(t - w);
        } else if (t == w) {
            const max = @backingInt(Waypoint.violet);
            const min = @backingInt(Waypoint.red);
            return @intCast(max - min + 1);
        } else {
            const max = @backingInt(Waypoint.violet);
            return @intCast(max - w + t + 1);
        }
    }
};

fn read_input(path: []const u8, io: Io, buffer: []u8) !void {
    const file = try Io.Dir.cwd().openFile(io, path, .{ .mode = .read_only });
    defer file.close(io);
    _ = try file.readPositionalAll(io, buffer, 0);
}

fn part1(program: []u8) u16 {
    var state: State = .{ .waypoint = .red };
    var count: u16 = 0;

    for (program) |char| {
        const next = waypoint_from_char(char) orelse continue;
        count += state.move(next);
    }

    return count;
}

fn part2(program: []u8) u16 {
    const cmp = struct {
        fn lessThan(_: void, l: u8, r: u8) bool {
            // HACK: always put .red first
            // this was annoying but heuristically we start at r -> r should be +6 off the bat
            if (waypoint_from_char(l).? == .red) {
                return true;
            }
            return @backingInt(waypoint_from_char(l).?) > @backingInt(waypoint_from_char(r).?);
        }
    };
    std.mem.sortUnstable(u8, program, {}, cmp.lessThan);
    return part1(program);
}
