const std = @import("std");

pub fn maina() !void {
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

    // Optional types: Because life( and code) isn't always certain

    const maybeValue: ?i32 = 10;

    if (maybeValue) |value| {
        std.debug.print("The number is {}\n", .{value});
    } else {
        std.debug.print("No number available \n", .{});
    }

    const furnature = [_]?i32{ 1, null, 3, null, 5 };
    var fan: i32 = 0;

    for (furnature) |furn| {
        if (furn) |notfurn| {
            fan += notfurn;
        } else {
            std.debug.print("Encountered a null value. \n", .{});
        }
    }

    std.debug.print("Sum of all non-null values: {}\n", .{fan});

    light: switch (@as(u8, 1)) {
        1 => {
            std.debug.print("Light is red. Cars stop \n", .{});
            continue :light 2; // Transition to Yellow
        },
        2 => {
            std.debug.print("Light is Yellow. Prepare to stop  \n", .{});
            continue :light 3; // Transition to Green
        },
        3 => {
            std.debug.print("Light is Green. Cars go. \n", .{});
            continue :light 4; // Transition to Pedestrian crossing
        },
        4 => {
            std.debug.print("Pedestrian crossing activated. Cars stop, people walk. \n", .{});
            return; // End of cycle.
        },
        else => unreachable,
    }

    defer std.debug.print("Wooh, i am first but I got to be the lastt...", .{});
    defer std.debug.print("I was the second but I got to be the first", .{});

    std.debug.print("Hello, whatever...", .{});
}

// ----------------------- Functions for the Efficient Programmer ---------

const MathOp = fn (a: i32, b: i32) i32;

fn applyOperation(op: MathOp, a: i32, b: i32) i32 {
    return op(a, b);
}

fn subtract(a: i32, b: i32) i32 {
    return a - b;
}

fn add(a: i32, b: i32) i32 {
    return a + b;
}

pub fn calculate() void {
    const difference = applyOperation(subtract, 5, 3);
    const sum = applyOperation(add, 4, 4);

    std.debug.print("sum: {}, difference: {}\n ", .{ sum, difference });
}

fn safeDivide(a: i32, b: i32) i32 {
    if (b != 0) {
        return a / b;
    } else {
        unreachable; // We should never have b == 0 here
    }
}

fn getNumber(code: u8) u8 {
    return switch (code) {
        1 => 52,
        2 => 84,
        else => unreachable,
    };
}

// Deferring decisions

pub fn main() void {
    defer std.debug.print("First defer...\n", .{});
    defer std.debug.print("Second defer...\n", .{});
    std.debug.print("I am a deferer function\n", .{});
}

export fn i_am_hungry() void {
    std.debug.print("I am going to be rich so soon", .{});
}

// --------------------------Error Handling---------------------------
