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

pub fn compy() !void {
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

fn screem_into_the_void(steps: u8) void {
    for (0..steps) |_| {
        std.debug.print("A", .{});
        std.time.sleep(1 * std.time.ns_per_s); // pause for dramatic effect
    }

    std.debug.print("!", .{});
}

const Data = struct {
    mutex: std.Thread.Mutex = .{},
    counter: u32 = 0,
};

fn increment_counter(context: ?*anyopaque) void {
    const data: *Data = @ptrCast(@alignCast(context.?));

    data.mutex.lock();
    defer data.mutex.unlock();

    data.counter += 1;
}

pub fn myutex() !void {
    const thread = try std.Thread.spawn(.{}, screem_into_the_void, .{@as(u8, 5)});
    std.debug.print("Main thread here, sipping tea...\n", .{});
    thread.join();

    std.debug.print("....................................................................\n", .{});

    var data: Data = .{};

    const threads = try std.heap.page_allocator.alloc(std.Thread, 2);
    defer std.heap.page_allocator.free(threads);

    for (threads) |*th| {
        th.* = try std.Thread.spawn(.{}, increment_counter, .{&data});
    }

    for (threads) |t| t.join();

    std.debug.print("Counter: {d} (Pray it's 2)\n", .{data.counter});
}

const AData = struct {
    counter: std.atomic.Value(u32) = std.atomic.Value(u32).init(0),
};

fn increment_atomic_counter(context: ?*anyopaque) void {
    const data: *Data = @ptrCast(@alignCast(context.?));
    _ = data.counter.fetchAdd(1, .seq_cst);
}

pub fn atomics() !void {
    var data: AData = .{};
    const threa = try std.heap.page_allocator.alloc(std.Thread, 2);
    defer std.heap.page_allocator.free(threa);

    for (threa) |*th| {
        th.* = try std.Thread.spawn(.{}, increment_atomic_counter, .{&data});
    }
    for (threa) |t| t.join();

    std.debug.print("Counter: {d} (Pray it's 2)\n", .{data.counter.load(.seq_cst)});
}

fn worker(slot: usize, task_id: usize) void {
    std.debug.print("Worker slot {d} executing task {d} \n", .{ slot, task_id });

    std.time.sleep(10 * std.time.ns_per_ms);
}

pub fn awesome() !void {
    const num_workers = 5;
    const num_tasks = 10;

    var threads: [num_workers]std.Thread = undefined;

    var next_task: usize = 0;

    while (next_task < num_tasks) {
        const remaining = num_tasks - next_task;
        const batch_size: usize = if (remaining < num_workers) remaining else num_workers;

        // Dispatch up to num_workers tasks in this batch

        var i: usize = 0;
        while (i < batch_size) : (i += 1) {
            const task_id = next_task + i;
            threads[i] = try std.Thread.spawn(.{}, worker, .{ i, task_id });
        }

        // Wait for current batch to finish before scheduling the next tasks.

        i = 0;
        while (i < batch_size) : (i += 1) {
            threads[i].join();
        }
        next_task += batch_size;
    }

    std.debug.print("All {d} tasks completed using {d} worker slots \n", .{ num_tasks, num_workers });
}

const c = @cImport({
    @cInclude("stdio.h");
    @cInclude("time.h");
});

pub fn main() !void {
    _ = c.printf("I am a great programmer. Even C say's so", "printf");

    var tm: c.tm = undefined;
    const timestamp = c.time(null);
    _ = c.localtime_s(&timestamp, &tm);

    std.debug.print("\nToday's date (according to C): {d}-{d}-{d}\n", .{ tm.tm_year + 1900, tm.tm_mon + 1, tm.tm_mday });
}
