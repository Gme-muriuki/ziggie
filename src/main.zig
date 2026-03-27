const std = @import("std");

pub fn main() !void {
    std.debug.print("Hello from James the greatest programmer to ever live\n", .{});

    const items = [_]i32{ 4, 5, 3, 4, 0 };
    var sum: i32 = 0;
    // for loop
    for (items) |item| {
        if (item == 0) {
            continue;
        }
        sum += item;
    }
    // Iterating over a portion of a collection
    for (items[0..2]) |item| {
        sum += item;
    }

    // Accessing indices
    for (items, 0..) |_, index| {
        sum += @intCast(index);
    }

    // Iterating over multiple collections: Because one isn't challenging enough

    const ages = [_]usize{ 1, 2, 3 };
    const teeth = [_]usize{ 3, 9, 32 };

    var total: usize = 0;

    for (ages, teeth) |age, tith| {
        total += age + tith;
    }

    std.debug.print("The sum is: {}\n", .{sum});
    std.debug.print("Total sum is: {}\n", .{total});

    // Using loops as expressions with else: Handling disappointment gracefully

    const pop = [_]i32{ 5, 4, 2, 1, 1, 1, 1 };
    var fam: i32 = 0;
    var stoppedAtIndex: usize = 0;

    const stoppedEarly = for (0.., pop) |i, population| {
        if (@mod(population, 2) == 0) {
            stoppedAtIndex = i;
            break true;
        }
        fam += population;
    } else false;

    std.debug.print("Samuel's family: {}\n", .{fam});

    if (stoppedEarly) {
        std.debug.print("Stopped at index: {}\n", .{stoppedAtIndex});
    }

    var count: usize = 0;

    outer: for (1..6) |_| {
        for (1..6) |_| {
            count += 1;
            break :outer;
        }
    }

    std.debug.print("Count after breaking out: {}\n", .{count});

    // inlining

    const nums = [_]i32{ 2, 4, 6 };
    var sam: usize = 0;

    inline for (nums) |num| {
        const T = switch (num) {
            2 => f32,
            4 => i8,
            6 => bool,
            else => unreachable,
        };
        sam += @typeName(T).len;
    }

    std.debug.print("Total length of type names: {}\n", .{sam});
}
