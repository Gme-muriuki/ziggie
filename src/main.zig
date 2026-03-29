const std = @import("std");
// --------------------------------------------------------------------
// --------------------------- Data, Memory, and Tools ----------------
// --------------------------------------------------------------------

// --------------------------- Organizing Data ------------------------
pub fn arrs() !void {
    // Arrays
    const msg = [_]u8{ 'h', 'e', 'l', 'l', 'o' };
    const alt_msg: [5]u8 = .{ 'h', 'e', 'l', 'l', 'o' };
    std.debug.print("I have messages for ya: {s}: {s} \n", .{ msg, alt_msg });

    comptime {
        const mem = std.mem;
        const assert = std.debug.assert;
        assert(mem.eql(u8, &msg, &alt_msg));
    }
}

// Iterating over arrays
test "iterate over an array" {
    const hello = "hello";
    var sum: usize = 0;

    for (hello) |msg| {
        sum += msg;
    }

    try std.testing.expect(sum == 'h' + 'e' + 'l' * 2 + 'o');
}

// Modifying arrays

test "modify an array" {
    var some_ints: [100]i32 = undefined;

    for (&some_ints, 0..) |*ints, idx| {
        ints.* = @intCast(idx);
    }

    try std.testing.expect(some_ints[10] == 10);
    try std.testing.expect(some_ints[99] == 99);
}

// Compile-time array magic
test "Zig comp time magic" {
    const part_one = [_]i32{ 1, 2, 3, 4, 5 };
    const part_two = [_]i32{ 6, 7, 8, 9, 0 };
    const all_of_it = part_one ++ part_two;

    comptime {
        std.debug.assert(std.mem.eql(i32, &all_of_it, &[_]i32{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 0 }));
    }
}

// compt time string magic
test "ziggie comp time magic strings" {
    const hello = "hello";
    const world = "world";

    const hello_world = hello ++ " " ++ world;

    comptime {
        std.debug.assert(std.mem.eql(u8, hello_world, "hello world"));
    }
}

pub fn main() !void {
    const all_zero = [_]u16{0} ** 10;

    comptime {
        std.debug.assert(all_zero.len == 10);
        std.debug.assert(all_zero[5] == 0);
    }

    const mat4x4 = [4][4]f32{
        [_]f32{
            1.0,
            1.1,
            1.2,
            1.3,
        },
        [_]f32{ 0.0, 0.1, 0.2, 0.3 },
        [_]f32{ 2.0, 2.1, 2.2, 2.3 },
        [_]f32{ 3.0, 3.1, 3.2, 3.3 },
    };

    std.debug.print("A 4 by 4 matrix: {s}\n", .{mat4x4});
}

test "0-terminated sentinel array" {
    const array = [_:0]u8{ 1, 2, 3, 4 };

    try std.testing.expect(@TypeOf(array) == [4:0]u8);
    try std.testing.expect(array.len == 4);
    try std.testing.expect(array[4] == 0);
}

// Slices: dynamic views into arrays

test "creating slices from arrays" {
    var stone_power = [_]u16{ 42, 17, 93, 58, 11, 99 };
    var known_at_runtime_zero: usize = 0;
    _ = &known_at_runtime_zero;

    const middle_stone = stone_power[known_at_runtime_zero..stone_power.len];

    try std.testing.expect(@TypeOf(middle_stone) == []u16);
    try std.testing.expect(middle_stone.len == 6);
    try std.testing.expect(middle_stone[0] == 42);
    try std.testing.expect(middle_stone[1] == 17);
}

test "slices protect you from yourself" {
    var stone_power = [_]u16{ 42, 17, 93, 58, 11, 99 };
    const subset = stone_power[1..3];
    try std.testing.expect(subset.len == 2);
}

// filtering and sub-slicing array

test "slices enabling runtime filtering" {
    var stones = [_]u16{ 42, 17, 93, 58, 11, 99 };
    var count_greater_than_50: usize = 0;

    for (stones) |stone| {
        if (stone > 50) {
            count_greater_than_50 += 1;
        }
    }
    try std.testing.expect(count_greater_than_50 == 3);
    const start_index: usize = 2;
    var length: usize = 3; // Suppose we know at runtime that thse good stones start at index 2;
    _ = &length;

    const good_stones = stones[start_index..][0..length];

    try std.testing.expect(@TypeOf(good_stones) == []u16);
    try std.testing.expect(good_stones[0] == 93);
    try std.testing.expect(good_stones[1] == 58);
    try std.testing.expect(good_stones[2] == 11);
}

// Treating strings as slices

test "strings as slices" {
    const spell_name: []const u8 = "Caldara's Blaze";

    // We want to isolate the substring "Blaze" at runtime.
    var start_of_substring: usize = 10;
    _ = &start_of_substring;
    const substring = spell_name[start_of_substring..];

    try std.testing.expect(@TypeOf(substring) == []const u8);
    try std.testing.expect(std.mem.eql(u8, substring, "Blaze"));
}

// Step 5: Sentinel-terminated slices (because some APIs are stuck in the past)

test "sentinel-terminated slices" {
    const legacy_name: [:0]const u8 = "Elixir";

    try std.testing.expect(legacy_name.len == 6);
    try std.testing.expect(legacy_name[6] == 0);

    var data = [_]u8{ 90, 91, 92 }; //no terminating 0 here...
    const good_slice = data[0..data.len];
    _ = good_slice;
    // Attempting to create a sentinel-terminated slice from data would panic:
    //  => const bad_slice = data[0..data.len :0];
    // => _ = bad_slice;
}
