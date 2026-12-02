const std = @import("std");

const waypoints = [_]u8{ 'r', 'o', 'y', 'g', 'b', 'v' };

const Robot = struct {
    pos: usize,

    fn init() Robot {
        return .{ .pos = 0 };
    }

    fn current(self: *const Robot) u8 {
        const seq = self.pos % waypoints.len;
        return waypoints[seq];
    }

    fn travelTo(self: *Robot, target: u8) void {
        if (std.mem.indexOf(u8, &waypoints, &.{target}) == null) {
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

fn instructionScored(from: u8) @TypeOf(waypoints) {
    const fromIndex = std.mem.indexOf(u8, &waypoints, &.{from});

    if (fromIndex == null) {
        return waypoints;
    }

    const rotateBy = fromIndex.? + 1;

    var result = waypoints;
    std.mem.reverse(u8, &result);
    std.mem.rotate(u8, &result, result.len - rotateBy);
    return result;
}

pub fn part1(program: []const u8) usize {
    var r = Robot.init();
    r.follow(program);
    return r.pos;
}

pub fn part2(allocator: std.mem.Allocator, program: []const u8) !usize {
    // create hashmap of instruction counts
    var counts: std.AutoHashMap(u8, usize) = .init(allocator);
    defer counts.deinit();

    for (program) |instruction| {
        if (std.mem.indexOf(u8, &waypoints, &.{instruction}) == null) {
            continue;
        }

        try counts.put(instruction, (counts.get(instruction) orelse 0) + 1);
    }

    // create new robot for tracking position
    var r = Robot.init();

    // choose the next best instruction
    outer: while (true) {
        const best = instructionScored(r.current());

        for (best) |instruction| {
            const count = counts.get(instruction) orelse 0;

            // do we have any of this instruction left?
            if (count == 0) {
                continue;
            }

            // update instruction count & robot
            try counts.put(instruction, count - 1);
            r.travelTo(instruction);

            continue :outer;
        }

        // breaking through the loop above means there are no instructions left
        break;
    }

    return r.pos;
}

pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();

    const allocator = arena.allocator();

    const program = @embedFile("data/day02.txt");

    std.debug.print("Part 1: {d}\n", .{part1(program)});
    std.debug.print("Part 2: {d}\n", .{try part2(allocator, program)});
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

test "instruction score" {
    // from a red space, r is the best, then v, b, ...
    try std.testing.expectEqualSlices(u8, &[_]u8{ 'r', 'v', 'b', 'g', 'y', 'o' }, &instructionScored('r'));

    // from b space, b is the best, then g, y, ...
    try std.testing.expectEqualSlices(u8, &[_]u8{ 'b', 'g', 'y', 'o', 'r', 'v' }, &instructionScored('b'));
}

test "example part 2" {
    const Case = struct {
        program: []const u8,
        expectedPos: usize,
    };

    const cases = [_]Case{
        .{ .program = "rybryb", .expectedPos = 32 },
        .{ .program = "vrvbvg", .expectedPos = 33 },
        .{ .program = "groovyyoyo", .expectedPos = 55 },
        .{ .program = "roygbvroygbvroygbv", .expectedPos = 103 },
    };

    for (cases) |case| {
        const actualPos = try part2(std.testing.allocator, case.program);
        try std.testing.expectEqual(case.expectedPos, actualPos);
    }
}
