const std = @import("std");

const Point = struct { x: usize, y: usize };

const Map = struct {
    values: []bool,
    size: usize,

    fn valueOf(self: *const Map, point: Point) bool {
        if (point.x >= self.size or point.y >= self.size) {
            return false;
        }

        const index = point.y * self.size + point.x;
        return self.values[index];
    }
};

fn parse(allocator: std.mem.Allocator, input: []const u8) !Map {
    var lines = std.mem.splitScalar(u8, input, '\n');

    var size: usize = 0;
    while (lines.next()) |line| {
        if (line.len == 0) {
            continue;
        }

        size += 1;
    }

    const output = try allocator.alloc(bool, size * size);
    @memset(output, false);

    lines.reset();

    var y: usize = 0;
    while (lines.next()) |line| {
        for (line, 0..) |char, x| {
            if (char == '#') {
                output[(y * size) + x] = true;
            }
        }

        y += 1;
    }

    return .{ .values = output, .size = size };
}

pub fn part1(map: Map) usize {
    var count: usize = 0;

    for (0..map.size) |y| {
        for (0..map.size) |x| {
            if (!map.valueOf(.{ .x = x, .y = y })) {
                continue;
            }

            const limit = @min(map.size - y, map.size - x);

            for (1..limit) |i| {
                if (map.valueOf(.{ .x = x + i, .y = y }) and
                    map.valueOf(.{ .x = x + i, .y = y + i }) and
                    map.valueOf(.{ .x = x, .y = y + i }))
                {
                    count += 1;
                }
            }
        }
    }

    return count;
}

pub fn part2(map: Map) usize {
    var count: usize = 0;

    for (0..map.size) |y| {
        for (0..map.size) |x| {
            if (!map.valueOf(.{ .x = x, .y = y })) {
                continue;
            }

            const limit = @min(map.size - y, map.size - x);

            for (0..(x + 1)) |dy| {
                for (1..limit) |dx| {
                    if (dy > x) {
                        continue;
                    }

                    if (map.valueOf(.{ .x = x + dx, .y = y + dy }) and
                        map.valueOf(.{ .x = x - dy, .y = y + dx }) and
                        map.valueOf(.{ .x = x + dx - dy, .y = y + dx + dy }))
                    {
                        count += 1;
                    }
                }
            }
        }
    }

    return count;
}

pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();

    const allocator = arena.allocator();

    const input = @embedFile("data/day03.txt");
    const map = try parse(allocator, input);
    defer allocator.free(map.values);

    std.debug.print("Part 1: {d}\n", .{part1(map)});
    std.debug.print("Part 2: {d}\n", .{part2(map)});
}

test "parse example" {
    const example = "#...#\n.....\n.....\n.....\n#...#\n";

    const actual = try parse(std.testing.allocator, example);
    defer std.testing.allocator.free(actual.values);

    try std.testing.expectEqualSlices(bool, &[_]bool{
        true,  false, false, false, true,
        false, false, false, false, false,
        false, false, false, false, false,
        false, false, false, false, false,
        true,  false, false, false, true,
    }, actual.values);
    try std.testing.expectEqual(5, actual.size);
}

test "part 1 examples" {
    const Case = struct { map: []const u8, expected: usize };

    const cases = [_]Case{
        .{ .map = "#...#\n.....\n.....\n.....\n#...#", .expected = 1 },
        .{ .map = ".#..#\n.....\n.....\n.#..#\n.....", .expected = 1 },
        .{ .map = ".....\n.....\n.##..\n.##..\n.....", .expected = 1 },
        .{ .map = "#.###\n.##.#\n##.##\n.#.#.\n.##.#", .expected = 1 },

        .{ .map = "#..#\n.##.\n.##.\n#..#", .expected = 2 },
        .{ .map = "#...#\n.....\n..#.#\n.....\n#.#.#", .expected = 2 },
        .{ .map = "#...#..\n.......\n..#...#\n.......\n#...#..\n.......\n..#...#", .expected = 2 },
        .{ .map = ".##..\n.##.#\n.....\n#.##.\n..##.", .expected = 2 },

        .{ .map = "#.#.#\n.....\n#.#.#\n.....\n#.#.#", .expected = 5 },

        .{ .map = "#####\n#####\n#####\n#####\n#####", .expected = 30 },
    };

    for (cases) |case| {
        const map = try parse(std.testing.allocator, case.map);
        defer std.testing.allocator.free(map.values);

        const actual = part1(map);

        try std.testing.expectEqual(case.expected, actual);
    }
}

test "part 2 examples" {
    const Case = struct { map: []const u8, expected: usize };

    const cases = [_]Case{
        .{ .map = "#...#\n.....\n.....\n.....\n#...#", .expected = 1 },
        .{ .map = ".#...\n....#\n.....\n#....\n...#.", .expected = 1 },
        .{ .map = "..#..\n.....\n#...#\n.....\n..#..", .expected = 1 },
        .{ .map = "....#..\n.......\n#......\n.......\n......#\n.......\n..#....", .expected = 1 },

        .{ .map = "#..#..#\n.......\n.......\n#..#..#\n.......\n.......\n#..#..#", .expected = 6 },
        .{ .map = "..#....\n....#..\n.#....#\n...#...\n#....#.\n..#....\n....#..", .expected = 6 },

        .{ .map = "#.###\n.##.#\n##.##\n.#.#.\n.##.#", .expected = 5 },

        .{ .map = "#######\n#######\n#######\n#######\n#######\n#######\n#######", .expected = 196 },
    };

    for (cases) |case| {
        const map = try parse(std.testing.allocator, case.map);
        defer std.testing.allocator.free(map.values);

        const actual = part2(map);

        try std.testing.expectEqual(case.expected, actual);
    }
}
