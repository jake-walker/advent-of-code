const std = @import("std");

const Count = struct { number: u32, count: u32 };

fn parse(allocator: std.mem.Allocator, input: []const u8) !std.ArrayList(u32) {
    var lines = std.mem.splitScalar(u8, input, '\n');
    var output: std.ArrayList(u32) = .empty;
    while (lines.next()) |part| {
        if (part.len == 0) {
            continue;
        }
        const i = try std.fmt.parseInt(u32, part, 10);
        try output.append(allocator, i);
    }
    return output;
}

fn countOccurrences(allocator: std.mem.Allocator, input: []const u32) !std.ArrayList(Count) {
    var map: std.AutoHashMap(u32, u32) = .init(allocator);
    defer map.deinit();

    for (input) |n| {
        const current = map.get(n);
        try map.put(n, (current orelse 0) + 1);
    }

    var counts: std.ArrayList(Count) = .empty;
    var iterator = map.iterator();

    while (iterator.next()) |entry| {
        try counts.append(allocator, .{ .number = entry.key_ptr.*, .count = entry.value_ptr.* });
    }

    std.mem.sort(Count, counts.items, {}, struct {
        fn lessThan(_: void, a: Count, b: Count) bool {
            return a.count < b.count;
        }
    }.lessThan);

    return counts;
}

pub fn part1(allocator: std.mem.Allocator, numbers: []const u32) !u32 {
    var counts = try countOccurrences(allocator, numbers);
    defer counts.deinit(allocator);

    const items = counts.items;
    const start = if (items.len > 3) items.len - 3 else 0;
    const largest = items[start..];

    var result: u32 = 1;

    for (largest) |entry| {
        result = result * entry.number;
    }

    return result;
}

pub fn part2(allocator: std.mem.Allocator, numbers: []const u32) !u32 {
    var counts = try countOccurrences(allocator, numbers);
    defer counts.deinit(allocator);

    const items = counts.items;
    const end = @min(items.len, 3);
    const smallest = items[0..end];

    var result: u32 = 1;

    for (smallest) |entry| {
        result = result * entry.number;
    }

    return result;
}

pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();

    const allocator = arena.allocator();

    const numbers = try parse(allocator, @embedFile("data/day01.txt"));

    std.debug.print("Part 1: {d}\n", .{try part1(allocator, numbers.items)});
    std.debug.print("Part 2: {d}\n", .{try part2(allocator, numbers.items)});
}

test "parse example" {
    const expected = [_]u32{ 57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76 };

    var actual = try parse(std.testing.allocator, @embedFile("data/day01-example.txt"));
    defer actual.deinit(std.testing.allocator);

    try std.testing.expectEqualSlices(u32, &expected, actual.items);
}

test "count occurrences and sort by count" {
    const input = [_]u32{ 4, 7, 4, 2, 7, 4 };
    const expected = [_]Count{
        .{ .number = 2, .count = 1 },
        .{ .number = 7, .count = 2 },
        .{ .number = 4, .count = 3 },
    };

    var actual = try countOccurrences(std.testing.allocator, &input);
    defer actual.deinit(std.testing.allocator);

    try std.testing.expectEqual(expected.len, actual.items.len);
    for (expected, actual.items) |want, got| {
        try std.testing.expectEqual(want.number, got.number);
        try std.testing.expectEqual(want.count, got.count);
    }
}

test "part 1 example" {
    const example = [_]u32{ 57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76 };
    try std.testing.expectEqual(@as(u32, 186276), part1(std.testing.allocator, &example));
}

test "part 2 example" {
    const example = [_]u32{ 57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76 };
    try std.testing.expectEqual(@as(u32, 193050), part2(std.testing.allocator, &example));
}
