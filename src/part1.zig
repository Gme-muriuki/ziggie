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

pub fn mean() void {
    defer std.debug.print("First defer...\n", .{});
    defer std.debug.print("Second defer...\n", .{});
    std.debug.print("I am a deferer function\n", .{});
}

export fn i_am_hungry() void {
    std.debug.print("I am going to be rich so soon", .{});
}

// --------------------------Error Handling---------------------------
// Enums: When you’re tired of magic numbers ruining your day

const Day = enum {
    Monday,
    Tuesday,
    Wednesday,
    Thursday,
    Friday,
    Saturday,
    Sunday,
};

pub fn day() !void {
    const today = Day.Sunday;
    if (today == .Sunday) {
        std.debug.print("Guess what? It's hump day!\n", .{});
    }
    const yesterday = Day.Saturday;
    const dayNumber = @intFromEnum(yesterday);
    std.debug.print("It's day number {d} of the week.\n", .{dayNumber});
}

const HttpStatus = enum(i32) {
    OK = 200,
    NotFound = 404,
    InternalServerError = 500,
};

pub fn http() !void {
    const status = HttpStatus.NotFound;
    const code = @intFromEnum(status);
    std.debug.print("HTTP status code: {d}\n", .{code});
}

const TrafficLight = enum {
    Red,
    Yellow,
    Green,

    pub fn isSafeToGo(self: TrafficLight) bool {
        return self == TrafficLight.Green;
    }
};

pub fn lighter() !void {
    const light = TrafficLight.Red;
    if (light.isSafeToGo()) {
        std.debug.print("Go ahead.\n", .{});
    } else {
        std.debug.print("Stop right there...!!\n", .{});
    }
}

const ErrorCode = enum {
    Success,
    Failure,
    NetworkTimeout, // Added a new field here. Now won't compile
};

fn handle_error(code: ErrorCode) !void {
    switch (code) {
        .Success => std.debug.print("Operation succeeded", .{}),
        .Failure => std.debug.print("Operation failed", .{}),
    }
}

const ExhaustiveEnum = enum(u16) {
    Success = 0,
    Failure = 1,
    _,
};

fn handle_exhaustive(code: ExhaustiveEnum) void {
    switch (code) {
        .Failure => std.debug.print("Operation failed.", .{}),
        .Success => std.debug.print("Operation succeeded", .{}),
        _ => std.debug.print("Unkown error code.", .{}),
    }
}

pub fn exh() !void {
    const errors = ExhaustiveEnum.Failure;
    handle_exhaustive(errors);
}

// Enum type information: Dive deeper if you dare

pub fn enuminfo() !void {
    const info = @typeInfo(Day);
    const enumInfo = info.@"enum";
    std.debug.print("Enum tag type: {s}\n", .{@typeName(enumInfo.tag_type)});

    inline for (enumInfo.fields) |field| {
        std.debug.print("Field: {s}\n", .{field.name});
    }
}

// -------------------Unions-----

const Data = union {
    intValue: i32,
    floatValue: f64,
    textValue: []const u8,
};

pub fn unity() !void {
    var input_data = Data{ .intValue = 42 };
    std.debug.print("Integer value: {d}\n", .{input_data.intValue});

    // Change the union to hold a float
    input_data = Data{ .floatValue = 3.142 };
    std.debug.print("Floating point value {d}\n", .{input_data.floatValue});

    // Now change it to hold string
    input_data = Data{ .textValue = "I love zig" };
    std.debug.print("Text value: {s}\n", .{input_data.textValue});
}

// -------------------Tagged Unions-----
const Result = union(enum) {
    Success: i32,
    Error: []const u8,
};

fn calc(input: i32) Result {
    if (input > 0) {
        return Result{ .Success = input * 2 };
    } else {
        return Result{ .Error = "Input must be non-negative" };
    }
}

pub fn tmain() !void {
    var res = calc(5);
    switch (res) {
        .Success => |value| std.debug.print("Calculation result {d}\n", .{value}),
        .Error => |err| std.debug.print("Error: {s}\n", .{err}),
    }

    // Modify the payload if it's a success.
    switch (res) {
        .Success => |*value| value.* += 5,
        .Error => |err| std.debug.print("Nasty: {s}\n", .{err}),
    }

    // Check the updated result
    switch (res) {
        .Success => |value| std.debug.print("Updated result: {d}\n", .{value}),
        .Error => |err| std.debug.print("Same old nasty bug: {s}\n", .{err}),
    }
}

const Response = union(enum) {
    Data: i32,
    message: []const u8,

    pub fn is_data(self: Response) bool {
        return @tagName(self) == false;
    }
};

pub fn nasty() !void {
    const resp = Response{ .Data = 100 };
    if (resp.is_data()) {
        std.debug.print("Received data: {d}\n", .{resp.Data});
    } else {
        std.debug.print("Received message", .{resp.message});
    }
}

// Errors now.... I promise.
const NetworkError = error{
    ConnectionLost,
    Timeout,
    InvalidResponse,
};

fn fetch_data(url: []const u8) ![]const u8 {
    if (url.len == 0) {
        return error.InvalidResponse;
    }

    return "For the love of zig";
}

pub fn mainer() !void {
    const data = try fetch_data("i love zig.com");

    std.debug.print("Data received: {s}\n", .{data});

    // Or we I could do
    _ = fetch_data("") catch |err| {
        std.debug.print("Failed terribly: {s}\n", .{@errorName(err)});
    };
}

const ParseError = error{
    InvalidFormat,
    InvalidCharacter,
};

fn parse_float(input: []const u8) ParseError!f64 {
    const result = std.fmt.parseFloat(f64, input) catch |err| {
        return switch (err) {
            std.fmt.ParseFloatError.InvalidCharacter => err.InvalidCharacter,
            else => err.InvalidFormat,
        };
    };

    return result;
}

pub fn mainas() !void {
    const result = std.fmt.parseFloat(f64, "3.1415") catch |err| {
        std.debug.print("Failed to parse float: {s}\n", .{@errorName(err)});
        return;
    };

    std.debug.print("Parsed float: {}\n", .{result});
}

// The errdefer statement: Cleaning up after errors

fn allocate_resources(alloc: std.mem.Allocator) !*u8 {
    const buffer = try alloc.alloc(u8, 1024);
    errdefer alloc.free(buffer);

    // perform operation that might fail
    parse_float("3.142") catch |err| {
        // The buffer will be freed automatically if an error occurs.
        return err;
    };

    return buffer;
}

// ------------------------------- Testing Your Zig Code --------------------

fn square(x: i32) i32 {
    return x * x;
}

test "square function should return the square of a number" {
    try std.testing.expect(square(3) == 9);
    try std.testing.expect(square(5) == 25);
    try std.testing.expect(square(-4) == 16);
}

fn safe_square(x: i32) !i32 {
    const ov = @mulWithOverflow(x, x);
    if (ov[1] != 0) {
        return error.ConnectionLost;
    }

    return ov[0];
}

test "safe square should return an error on overflow" {
    try std.testing.expectError(error.ConnectionLost, safe_square(46341));
}

fn parse_int(s: []const u8) !i32 {
    return std.fmt.parseInt(i32, s, 10);
}

test "parse int should return an error for invalid input" {
    const invalid_input = "not a number";
    const result = parse_int(invalid_input);

    try std.testing.expectError(std.fmt.ParseIntError.InvalidCharacter, result);
}

// Leveraging the testing allocator

test "memory allocation should not leak" {
    var allocator = std.testing.allocator;

    const buffer = allocator.alloc(u8, 1024);
    defer allocator.free(buffer);

    // Perform operations on buffer

    // At the end of the test, the testing framework checks for leaks automatically.
}

// Filtering test

test "this test is not yet ready" {
    //
}

// Doctests

/// Reverses the given string
///
/// ```zig
/// const reversed = reverse("Zig");
///  // reversed == "giZ";
/// ```
pub fn reverse() !void {}
pub fn main() !void {}
