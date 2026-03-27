const std = @import("std");

pub fn main() !void {
    std.debug.print("Hello from James the greatest programmer to ever live\n", .{});

    const items = [_]i32{ 4, 5, 3, 4, 0 };
    var sum: i32 = 0;

    for (items) |item| {
        if (item == 0) {
            continue;
        }
        sum += item;
    }

    std.debug.print("The sume is: {}\n", .{sum});
}
