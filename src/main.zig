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

pub fn oh() !void {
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

//  Structs: My own custom data (because I'm special)
const expect = std.testing.expect;

const Spell = struct {
    name: []const u8,
    mana_cost: u32,
    potency: f32,
};
test "defining and using a simple struct " {

    // Initializing a struct literal-just fill in all the fields.
    const fireball = Spell{
        .name = "Fireball",
        .mana_cost = 24,
        .potency = 0.75,
    };

    try expect(std.mem.eql(u8, fireball.name, "Fireball"));
    try expect(fireball.mana_cost == 24);
    try expect(fireball.potency == 0.75);
}

// Adding functions to structs

const Wizard = struct {
    health: f32,
    mana: u32,

    pub fn attack(self: *Wizard, spell: Spell) bool {
        if (self.mana < spell.mana_cost) {
            return false;
        }

        self.mana -= spell.mana_cost;

        return true;
    }
};

test "struct methods" {
    var goblin = Wizard{ .health = 100.0, .mana = 50 };
    const frost_bolt = Spell{ .name = "Frost Bolt", .mana_cost = 30, .potency = 0.6 };

    try expect(goblin.attack(frost_bolt) == true);
    try expect(goblin.mana == 20);

    try expect(goblin.attack(frost_bolt) == false);
}

// Namespaced declaration and empty structs
test "struct constants and empty structs" {
    const Alchemy = struct {
        pub const BASE_MULTIPLIER = 2.5;
    };
    const EmptySpace = struct {
        pub const PI = 3.142;
    };

    try expect(@sizeOf(EmptySpace) == 0);
    try expect(EmptySpace.PI == 3.142);

    const result = 10.0 * Alchemy.BASE_MULTIPLIER;
    try expect(result == 25.0);
}

// Field parent pointers

fn boost_mana(mana_ptr: *u32, amount: u32) void {
    const creature_ptr: *Wizard = @fieldParentPtr("mana", mana_ptr);
    creature_ptr.mana += amount;
}

test "field parent pointer" {
    var elf = Wizard{ .health = 150.0, .mana = 10 };
    boost_mana(&elf.mana, 40);
    try expect(elf.mana == 50);
}

// Default field values done right
test "default field values" {
    const Potion = struct {
        strength: u16 = 10,
        flavor_rating: u8,
    };

    // Only specify flavor_rating, strength defaults to 10.
    const brew = Potion{ .flavor_rating = 8 };

    try expect(brew.strength == 10);
    try expect(brew.flavor_rating == 8);
}

// Packed structs

test "packed struct example" {
    const TinyData = packed struct {
        high: u4,
        low: u4,
    };

    const data = TinyData{ .high = 0xA, .low = 0x5 };
    try expect(data.high == 0xA);
    try expect(data.low == 0x5);
    try expect(@sizeOf(TinyData) == 1);
}

// Anonymous structs and tuple
fn check(settings: anytype) !void {
    try expect(settings.max_health == 200);
    try expect(settings.respawn_enabled);
}
test "anonymous structs" {
    try check(.{ .max_health = 200, .respawn_enabled = true });
}

test "tuples" {
    const hero_stats = .{ 100, 50.5, "strong" };
    try expect(hero_stats.len == 3);
    try expect(hero_stats.@"0" == 100);
    try expect(hero_stats.@"2"[0] == 's');
}

test "omg" {
    std.debug.print("omg! there is no wifi\n", .{});
}

test "managing player health using pointers" {
    const npc_health: i32 = 100;
    const npc_health_ptr = &npc_health;
    try expect(npc_health_ptr.* == 100);
    try expect(@TypeOf(npc_health_ptr) == *const i32);

    var player_health: i32 = 150;
    const player_health_ptr = &player_health;
    try expect(@TypeOf(player_health_ptr) == *i32);

    player_health_ptr.* -= 20;
    try expect(player_health_ptr.* == 130);
    try expect(player_health == 130);
}

test "upgrading player inventory slots using pointers" {
    var inventory_slots = [_]u8{ 1, 2, 3, 4, 5, 6 };
    const slot_ptr = &inventory_slots[2];

    try expect(@TypeOf(slot_ptr) == *u8); // Pointer to a mutable u8
    try expect(slot_ptr.* == 3);

    slot_ptr.* += 1;
    try expect(inventory_slots[2] == 4); // 3rd slot is now at level 4
}

test "debugging spawn points with pointer math" {
    const spawn_poit_ptr: *usize = @ptrFromInt(0xdeadbee0);

    const addr = @intFromPtr(spawn_poit_ptr);
    try expect(@TypeOf(addr) == usize);
    try expect(addr == 0xdeadbee0);
}

test "open the loot box (pointer casting)" {
    const loot_bytes = [_]u8{ 0x12, 0x34, 0x56, 0x78 };

    const loot_value_ptr: *const u32 = @alignCast(@ptrCast(&loot_bytes[0]));

    try expect(loot_value_ptr.* == 0x78563412);
}

test "bitCast for decoding item ID" {
    const item_id: u32 = 0x12345678;
    const item_id_bytes: [4]u8 = @bitCast(item_id);

    try expect(item_id_bytes[0] == 0x78);
    try expect(item_id_bytes[1] == 0x56);
    try expect(item_id_bytes[2] == 0x34);
    try expect(item_id_bytes[3] == 0x12);
}

test "slice syntax on pointers" {
    var y: i32 = 5678;
    const y_ptr = &y;
    const y_array_ptr = y_ptr[0..1];
    const y_many_ptr: [*]i32 = y_array_ptr;

    try expect(@TypeOf(y_many_ptr) == [*]i32);
    try expect(y_many_ptr[0] == 5678);
}

test "pointer arithmetic" {
    const arr = [_]i32{ 1, 2, 3, 4 };
    var ptr: [*]const i32 = &arr;

    try expect(ptr[0] == 1);
    ptr += 1; // move forward one element.
    try expect(ptr[0] == 2);
}

// Allocators in Zig

fn enchanted_sword(alloc: std.mem.Allocator) std.mem.Allocator.Error![]u8 {
    var sword_stats = [5]u8{ 'S', 'l', 'a', 's', 'h' };
    const stats_cpy = try alloc.alloc(u8, sword_stats.len);

    @memcpy(stats_cpy, &sword_stats);

    return stats_cpy;
}

const Sword = struct {
    stats: []u8,

    pub fn init(allocator: std.mem.Allocator, stats: []const u8) !*Sword {
        // Allocate memory for the struct
        const sword_ptr = try allocator.create(Sword);
        errdefer allocator.destroy(sword_ptr);

        // Allocate memroy for the sword stats
        sword_ptr.stats = try allocator.alloc(u8, stats.len);
        @memcpy(sword_ptr.stats, stats);

        return sword_ptr;
    }

    pub fn deinit(self: *Sword, allocator: std.mem.Allocator) void {
        // Free the memory for the stats.
        allocator.free(self.stats);

        // Destroy the struct itself
        allocator.destroy(self);
    }
};

//  Testing allocators: std.testing.allocator:

const battleCry = "Victory";

test "Sword initialization and cleanup" {
    const allocator = std.testing.allocator;
    const sword_ptr = try Sword.init(allocator, battleCry);

    defer Sword.deinit(sword_ptr, allocator);

    // Ensure the stats were copied correctly
    try std.testing.expectEqualStrings(battleCry, sword_ptr.stats);
}

// Handling allocation failures: std.testing.failing_allocator

test "Sword init and deinit" {
    const alloc = std.testing.failing_allocator;
    const sword = Sword.init(alloc, battleCry);

    try std.testing.expectError(error.OutOfMemory, sword);
}

// FixedBufferAllocator: Your first real allocator
pub fn fbas() !void {
    var buffer: [1024]u8 = undefined;
    var fba = std.heap.FixedBufferAllocator.init(&buffer);

    const allocator = fba.allocator();

    const slice = try allocator.alloc(u8, 512); // Allocate 512 bytes
    defer allocator.free(slice); // Free it when you're done

    std.debug.print("Allocated: {d} bytes from FixedBufferAllocator \n", .{slice.len});
}

fn cat_alloc(allocator: std.mem.Allocator, a: []const u8, b: []const u8) ![]u8 {
    const result = try allocator.alloc(u8, a.len + b.len);
    @memcpy(result[0..a.len], a);
    @memcpy(result[a.len..], b);

    return result;
}

test "Concatenating strings with fba" {
    var buffer: [64]u8 = undefined;
    var fba = std.heap.FixedBufferAllocator.init(&buffer);
    const allocator = fba.allocator();

    const hello = "Hello, ";
    const world = "world!";

    const result = try cat_alloc(allocator, hello, world);
    defer allocator.free(result);

    try std.testing.expectEqualStrings(result, "Hello, world!");
}

const Entity = struct {
    id: u32,
    name: []const u8,
};

fn create_entity(allocator: std.mem.Allocator, count: usize) ![]Entity {
    return try allocator.alloc(Entity, count);
}

test "Allocating structs with fba" {
    var buffer: [128]u8 = undefined;
    var fba = std.heap.FixedBufferAllocator.init(&buffer);
    const allocator = fba.allocator();

    const entities = try create_entity(allocator, 3);
    defer allocator.free(entities);

    entities[0] = .{ .id = 1, .name = "Hero" };
    entities[1] = .{ .id = 2, .name = "Villain" };
    entities[2] = .{ .id = 3, .name = "James" };

    try std.testing.expectEqual(entities[0].id, 1);
    try std.testing.expectEqualStrings(entities[1].name, "Villain");
}

pub fn gpas() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{
        .safety = true,
        .enable_memory_limit = true,
        .retain_metadata = true,
    }){};

    // const gpa = std.heap.GeneralPurposeAllocator.init;

    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const memory = try allocator.alloc(u8, 512);
    defer allocator.free(memory);

    std.debug.print("Allocated {} bytes \n", .{memory.len});
}

pub fn page() !void {
    // Page allocators
    const allocator = std.heap.page_allocator;
    const memo = try allocator.alloc(u8, 8192); // Allocate 2 pages on a 4 KB system

    defer allocator.free(memo);

    std.debug.print("Allocated {} bytes \n", .{memo.len});
}

pub fn are() !void {
    // The arena allocator
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);

    defer arena.deinit();
    const allocator = arena.allocator();

    // allocate memory
    const memory1 = try allocator.alloc(u8, 100);
    const memory2 = try allocator.alloc(u8, 200);

    std.debug.print("Allocated {} and {} bytes \n", .{ memory1.len, memory2.len });
    // No need to free individually; `defer arena.deinit()` will take care of everything
}

pub fn arenaz() !void {
    var arenas = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arenas.deinit();

    const allocator = arenas.allocator();

    for ([_]usize{ 256, 512, 1024 }) |alloc_size| {
        const memory = try allocator.alloc(u8, alloc_size);
        std.debug.print("Allocated {} bytes\n", .{memory.len});

        // Reset the arena to reuse memory
        _ = arenas.reset(.retain_capacity);
    }
}

// ----------------- Standard library ------------------------------
pub fn more() !void {
    const alloc = std.heap.FixedBufferAllocator.init(&[1024]u8);

    var list = std.ArrayList(u8).init(alloc);
    // append
    try list.append(42);
    // capacity
    try list.ensureTotalCapacity(1000);

    // The unmanaged horde
    const hoader = std.ArrayListUnmanaged(u8){};
    _ = hoader; // autofix
    // Me: "I'll handle the allocator  myself, thanks."
    // Also me: [later, sweating] "Why is there a buffer overflow in production?"

    // Hashmaps
    var maps = std.AutoHashMap(u32, u32).init(std.mem.Allocator);
    defer maps.deinit();

    try maps.put(42, 9001);
    if (maps.get(42)) |value| {
        std.debug.print("Found it: {}\n", .{value});
    }

    _ = maps.remove(42);
}

// File I/O: reading, writing, and wrangling files like a boss

pub fn filer() !void {
    // Reading files
    const file = try std.fs.cwd().openFile("secret_plans.txt", .{
        .read = true,
    });

    defer file.close();
}

pub fn files() !void {
    const alloc = std.heap.page_allocator;
    const file = try std.fs.cwd().openFile("love.txt", .{});
    const data = try file.readToEndAlloc(alloc, 1024);

    defer alloc.free(data);

    std.debug.print("File contents: {s}\n", .{data});

    // Writing files
    const new_file = try std.fs.cwd().createFile("achievements.txt", .{});

    defer new_file.close();

    const message = "Defeated the Boss Monster 3.2s";
    _ = try new_file.writeAll(message);
}

const Chess = extern struct {
    health: u32,
    mana: u32,
    level: u16,
};

pub fn bfile() !void {
    //save the player state
    var player = Chess{ .health = 100, .mana = 50, .level = 42 };
    const cfile = try std.fs.cwd().createFile("chess.txt", .{});

    try cfile.writeAll(std.mem.asBytes(&player));

    // Load it back

    const allocator = std.heap.page_allocator;
    const saved_data = try cfile.readToEndAlloc(allocator, @sizeOf(Chess));

    const loaded_player = std.mem.bytesToValue(Chess, saved_data);

    std.debug.print("You say what now?? {}\n", .{loaded_player});
}

pub fn reader() !void {
    const file = try std.fs.cwd().openFile("love.txt", .{});

    defer file.close();
    // File sync: The ritual of flushing
    try file.writeAll("Critical quest data: DO NOT CORRUPT");
    try file.sync();

    // Sync just the data (metadata can wait)
    // try file.syncDataOnly();

    // File seeking
    try file.seekTo(0); // Rewind to the beginning (like a save point)
    const pos = try file.getPos(); // "Where am I?";
    _ = pos;

    try file.seekBy(-10); // Step back 10 bytes

    // Error handling
    const maybe_file = std.fs.cwd().openFile("config.json", .{}) catch |err| {
        std.debug.print("Failed to open file {s}\n", .{@errorName(err)});
        return;
    };
    _ = maybe_file;

    //  Hard links
    // Forge a hard link (two files, one soul)
    try std.fs.cwd().symLink("love.txt", "maybe_love.txt", .{});

    // Break the link (the data survives in Valhalla)
    try std.fs.cwd().deleteFile("love.txt");
}

pub fn logger() !void {
    // Open a file in "append-only" mode
    const log_file = try std.fs.cwd().createFile("combat.log", .{
        .append = true,
    });
    _ = log_file;

    // Create a file exclusively (fails if it exists)
    const vault = try std.fs.cwd().createFile("loot.dat", .{
        .exclusive = true,
    });

    _ = vault;

    // Truncate a file to zero on open (delete it's content);
    const clean_slate = try std.fs.cwd().openFile("save.txt", .{ .truncate = true });
    _ = clean_slate;
}

// Advanced error recovery: the phoenix protocol

fn write_with_retry(file: std.fs.File, data: []const u8) !void {
    while (true) {
        file.writeAll(data) catch |err| {
            if (err == error.Interrupted) continue; // Retry
            return err; // Surrender to other errors.
        };
        break;
    }
}

pub fn stds() !void {
    // const name = "Zig";
    // const power_level = 9001;

    // std.debug.print("Name: {s: 0>4}\n", .{name});
    // std.debug.print("Power level: {d: *<4}\n", .{power_level});
    var rng = std.Random.DefaultPrng.init(42); // The answer to life, the universe, and bad RNG;

    std.debug.print("Rng: {}\n", .{rng});
    const damage = rng.random().intRangeAtMost(u16, 1, 100); // Roll for initiative

    std.debug.print("Wow...: {}\n", .{damage});

    // Iterators
    // std.mem.SplitIterator
    const data = "Zig, Typescript, Rust, Go";
    var iter = std.mem.splitAny(u8, data, ",");
    while (iter.next()) |lang| {
        std.debug.print("My favourite language: {s}\n", .{lang});
    }

    // std.mem.TokenIterator
    const cli_args = " zig build -Doptimize=ReleaseFast ";
    var iter_tok = std.mem.tokenizeAny(u8, cli_args, " ");
    while (iter_tok.next()) |build| {
        std.debug.print("Build args: {s}\n", .{build});
    }

    // Sorting
    var enemies = [_]u8{ 'Z', 'D', 'A', 'G' };
    _ = &enemies;

    std.sort.block(u8, &enemies, {}, comptime std.sort.asc(u8));

    std.debug.print("Sorted: {s}\n", .{enemies});
}

const Bite = struct {
    name: []const u8,
    score: u32,
};

pub fn main() !void {
    // var bitten = [_]Bite{
    //     .{ .name = "Ziggy", .score = 99 },
    //     .{ .name = "Rusty", .score = 99.5 },
    // };
    // // sort by ascending score.
    // std.sort.block(Bite, &bitten, {}, struct {
    //     pub fn lessThan(_: void, a: Bite, b: Bite) bool {
    //         return a.score > b.score;
    //     }
    // }.lessThan);
    const data = [_]u8{ 1, 2, 3, 4, 5 };
    _ = &data;
    process_chunk(&data);
}

fn process_chunk(input: []u8) !void {
    var timer = try std.time.Timer.start();
    var i: usize = 0;

    while (i < input.len) {
        const end = @min(i + 64, input.len);
        const chunk = input[i..end];
        for (chunk) |*byte| {
            if (byte.* == 0xFF) byte.* = 0x00;
        }
        i += 64;
    }

    const elapsed = timer.read();
    std.debug.print("Processed in {d} ns\n", .{elapsed});
}

// ------------------------------------------------------------------------
// ------------------------------Packing-----------------------------------
// ------------------------------------------------------------------------
