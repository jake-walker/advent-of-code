const std = @import("std");

fn expandInto(allocator: std.mem.Allocator, pattern: []u8, alphabet: []const u8, index: usize, results: *std.ArrayList([]u8)) !void {
    if (index == pattern.len) {
        try results.append(allocator, try allocator.dupe(u8, pattern));
        return;
    }

    if (pattern[index] == '?') {
        for (alphabet) |letter| {
            pattern[index] = letter;
            try expandInto(allocator, pattern, alphabet, index + 1, results);
        }
        pattern[index] = '?';
    } else {
        try expandInto(allocator, pattern, alphabet, index + 1, results);
    }
}

fn expandPattern(allocator: std.mem.Allocator, input: []const u8, alphabet: []const u8) ![][]u8 {
    const pattern = try allocator.dupe(u8, input);
    defer allocator.free(pattern);

    var results: std.ArrayList([]u8) = .empty;
    errdefer {
        for (results.items) |item| allocator.free(item);
        results.deinit(allocator);
    }

    try expandInto(allocator, pattern, alphabet, 0, &results);
    return try results.toOwnedSlice(allocator);
}

fn searchRepeating(allocator: std.mem.Allocator, barcode: []const u8) !?usize {
    for (1..barcode.len + 1) |stride| {
        const rawInstruction = barcode[0..stride];

        const instructionCandidates = try expandPattern(allocator, rawInstruction, "roygbv");

        defer {
            for (instructionCandidates) |item| allocator.free(item);
            allocator.free(instructionCandidates);
        }

        outer: for (instructionCandidates) |instruction| {
            for (barcode, 0..) |char, i| {
                // if the char is a wildcard it can match anything
                if (char == '?') {
                    continue;
                }

                if (instruction[i % instruction.len] == char) {
                    continue;
                }

                // instruction does not match, move to the next
                continue :outer;
            }

            return instruction.len;
        }
    }

    return null;
}

pub fn part1(allocator: std.mem.Allocator, input: []const u8) !usize {
    var lines = std.mem.splitScalar(u8, input, '\n');
    var output: usize = 0;

    while (lines.next()) |line| {
        if (line.len == 0) {
            continue;
        }

        const result = try searchRepeating(allocator, line);

        output += result.?;
    }

    return output;
}

fn removeNewlines(allocator: std.mem.Allocator, input: []const u8) ![]u8 {
    const output = try allocator.alloc(u8, input.len);
    errdefer allocator.free(output);

    var len: usize = 0;
    for (input) |byte| {
        if (byte != '\n' and byte != '\r') {
            output[len] = byte;
            len += 1;
        }
    }

    return try allocator.realloc(output, len);
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !usize {
    const barcode = try removeNewlines(allocator, input);
    defer allocator.free(barcode);

    const result = try searchRepeating(allocator, barcode);

    return result.?;
}

pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();

    const allocator = arena.allocator();

    const input = @embedFile("data/day04.txt");

    std.debug.print("Part 1: {d}\n", .{try part1(allocator, input)});
    // std.debug.print("Part 2: {d}\n", .{try part2(allocator, input)});
}

test "expand pattern multiple wildcards" {
    const expected = [_][]const u8{
        "aabca", "aabcb", "aabcc",
        "babca", "babcb", "babcc",
        "cabca", "cabcb", "cabcc",
    };

    const results = try expandPattern(std.testing.allocator, "?abc?", "abc");
    defer {
        for (results) |item| std.testing.allocator.free(item);
        std.testing.allocator.free(results);
    }

    try std.testing.expectEqual(expected.len, results.len);

    for (expected, results) |want, got| {
        try std.testing.expectEqualStrings(want, got);
    }
}

test "expand pattern no wildcards" {
    const results = try expandPattern(std.testing.allocator, "abc", "abc");
    defer {
        for (results) |item| std.testing.allocator.free(item);
        std.testing.allocator.free(results);
    }

    try std.testing.expectEqual(1, results.len);
    try std.testing.expectEqualStrings("abc", results[0]);
}

test "example search repeating" {
    const Case = struct {
        barcode: []const u8,
        expected: usize,
    };

    const cases = [_]Case{ .{ .barcode = "rgbrgbrgbr", .expected = 3 }, .{ .barcode = "?rv", .expected = 2 }, .{ .barcode = "o??v???y", .expected = 5 }, .{ .barcode = "??bg?v??", .expected = 4 }, .{ .barcode = "??b?????", .expected = 1 }, .{ .barcode = "???", .expected = 1 } };

    for (cases) |case| {
        const actual = try searchRepeating(std.testing.allocator, case.barcode);

        try std.testing.expectEqual(case.expected, actual.?);
    }
}

test "part 1 example" {
    const input = "rgbrgbrgbr\n?rv\no??v???y\n??bg?v??\n??b?????\n???";

    const actual = try part1(std.testing.allocator, input);

    try std.testing.expectEqual(16, actual);
}
