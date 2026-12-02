const std = @import("std");

const Robot = struct {
    pos: usize,

    fn init() Robot {
        return .{ .pos = 0 };
    }

    fn current(self: *const Robot) u8 {
        const seq = self.pos % 6;
        return switch (seq) {
            0 => 'r',
            1 => 'o',
            2 => 'y',
            3 => 'g',
            4 => 'b',
            else => 'v',
        };
    }

    fn travelTo(self: *Robot, target: u8) void {
        if (target != 'r' and target != 'o' and target != 'y' and target != 'g' and target != 'b' and target != 'v') {
            return;
        }

        self.pos += 1;
        while (self.current() != target) {
            self.pos += 1;
        }
    }

    fn follow(self: *Robot, program: []const u8) void {
        for (program) |waypoint| {
            self.travelTo(waypoint);
        }
    }
};

pub fn part1(program: []const u8) usize {
    var r = Robot.init();
    r.follow(program);
    return r.pos;
}

pub fn main() !void {
    const program = @embedFile("data/day02.txt");

    std.debug.print("Part 1: {d}\n", .{part1(program)});
}

test "example" {
    const Case = struct {
        program: []const u8,
        expectedPos: usize,
    };

    const cases = [_]Case{
        .{ .program = "obbvb", .expectedPos = 16 },
        .{ .program = "roygbv", .expectedPos = 11 },
        .{ .program = "vbgyor", .expectedPos = 30 },
        .{ .program = "vvvvvv", .expectedPos = 35 },
    };

    for (cases) |case| {
        var r = Robot.init();

        try std.testing.expectEqual('r', r.current());

        r.follow(case.program);

        try std.testing.expectEqual(case.expectedPos, r.pos);
    }
}
