const std = @import("std");

const asterix = @import("asterix");

const cat062_packet = [_]u8{
    // ASTERIX header
    0x3E, // CAT = 062
    0x00,
    0x40, // LEN = 64 bytes

    // FSPEC
    // Example: I062/010, I062/040, I062/105, I062/185, I062/380 present
    0xF8,
    0x0E,

    // -----------------------
    // I062/010 Data Source ID
    // -----------------------
    0x01, // SAC
    0x02, // SIC

    // -----------------------
    // I062/040 Track Number
    // -----------------------
    0x01,
    0x25, // Track number = 293

    // -----------------------
    // I062/105 Position WGS84
    // Latitude (24 bit)
    // Longitude (24 bit)
    // -----------------------
    0x12,
    0x34,
    0x56,

    0x23,
    0x45,
    0x67,

    // -----------------------
    // I062/185 Velocity
    // -----------------------
    0x01,
    0x20,
    0xFF,
    0xE0,

    // -----------------------
    // I062/380 Aircraft Derived Data
    // -----------------------

    // Target Address (ICAO 24 bit)
    0x4B,
    0xA7,
    0x42,

    // Target Identification
    // "BAW123  "
    0x42,
    0x41,
    0x57,
    0x31,
    0x32,
    0x33,
    0x20,
    0x20,
};

pub fn main(init: std.process.Init) !void {
    var write_buf: [4096]u8 = undefined;
    var stdout_wrtiter = std.Io.File.stdout().writer(init.io, &write_buf);
    const stdout = &stdout_wrtiter.interface;

    const message = try asterix.decode(&cat062_packet);

    // print json
    const options: std.json.Stringify.Options = .{ .emit_strings_as_arrays = false, .emit_null_optional_fields = false, .whitespace = .indent_4 };

    const output = try std.json.Stringify.valueAlloc(init.arena.allocator(), message, options);

    try stdout.print("{s}\n", .{output});
    stdout.flush() catch {};
}
