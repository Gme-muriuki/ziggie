const std = @import("std");
//----------------------------------------------------------------------------
//------------------Advanced Zig and Real- World Application------------------
//----------------------------------------------------------------------------

//---------------------------Sophisticated Topics----------------------------

// comptime: The time machine you didn’t know you needed

fn add() i32 {
    return 3 + 3;
}

fn comp_add(x: comptime_int, y: comptime_int) comptime_int {
    return x + y;
}

fn my_func(comptime x: i32) void {
    comptime {
        if (x < 0) {
            @compileError("x must be non-negative");
        }
    }
}

fn factorial(comptime n: u32) comptime_int {
    if (n == 0) {
        return 1;
    } else {
        return n * factorial(n - 1);
    }
}

pub fn nono() !void {
    const x = comptime add();
    _ = x;
    const sum = comptime comp_add(234, 5678);
    _ = sum;

    // const array_size = 10;
    comptime {
        // std.debug.assert(array_size > 10);
        const result = factorial(5);
        std.debug.print("Result from compile time: {d}\n", .{result});
    }
}

fn fixedArray(comptime T: type, comptime size: usize) type {
    return [size]T;
}

fn Pair(comptime T: type) type {
    return struct {
        begin: T,
        end: T,

        pub fn isBetween(this: @This(), other: T) bool {
            return this.begin <= other and other < this.end;
        }
    };
}

test "pair of types" {
    const pair_of_ints = Pair(i32){ .begin = 2, .end = 14 };
    std.debug.print("{d} {d} {any}\n", .{ pair_of_ints.begin, pair_of_ints.end, pair_of_ints.isBetween(3) });

    const pair_of_floats = Pair(f64){ .begin = 0.2, .end = 0.4 };
    std.debug.print("{d} {d} {any}\n", .{ pair_of_floats.begin, pair_of_floats.end, pair_of_floats.isBetween(0.22) });
}

const NewType = @Type(std.builtin.Type{
    .int = .{
        // .signedness =
        // .bits =
    },
});

fn generate_struct(comptime field_names: []const []const u8, comptime field_types: []const type) type {
    var fields: [field_names.len]std.builtin.Type.StructField = undefined;

    for (field_names, 0..) |name, index| {
        fields[index] = .{
            .name = name[0.. :0],
            .type = field_types[index],
            .default_value_ptr = null,
            .is_comptime = false,
            .alignment = @alignOf(field_types[index]),
        };
    }

    return @Type(std.builtin.Type{
        .@"struct" = .{
            .layout = .auto,
            .fields = &fields,
            .decls = &.{},
            .is_tuple = false,
        },
    });
}

fn processValues(value: anytype) void {
    const T = @TypeOf(value);
    comptime {
        if (T == i32) {
            std.debug.print("It's an integer: {}\n", .{value});
        } else if (T == f32) {
            std.debug.print("It's a float: {}\n", .{value});
        } else {
            @compileError("Unsupported type: " ++ @typeName(T));
        }
    }
}

// Or even better
fn processValuesBetter(value: anytype) void {
    switch (@TypeOf(value)) {
        i32 => std.debug.print("It's an integer: {}\n", .{value}),
        f32 => std.debug.print("It's a float: {}\n", .{value}),
        else => @compileError("Unsupported type: " ++ @typeName(value)),
    }
}

pub fn main() !void {
    const int_array = fixedArray(i32, 5);
    const bools = fixedArray(bool, 10);

    std.debug.print("ints: {} bools: {}\n", .{ int_array, bools });

    const my_struct = generate_struct(&[_][]const u8{ "id", "name", "score" }, &[_]type{ i32, []const u8, f32 });

    const instance = my_struct{
        .id = 42,
        .name = "Zigget",
        .score = 95.5,
    };

    std.debug.print("What do I have here: {}\n", .{instance});
}
