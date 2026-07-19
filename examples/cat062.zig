const std = @import("std");

const asterix = @import("asterix");

const cat062_packet = [_]u8{
    // ===============================
    // ASTERIX Header
    // ===============================
    0x3E, // Category = 62
    0x00, 0x0A, // Length = 10 bytes

    // ===============================
    // FSPEC
    // FRN1  I062/010
    // FRN3  I062/015
    // FRN12 I062/040
    // ===============================
    0xA1, 0x08,

    // I062/010 Data Source Identifier
    0x01, // SAC
    0x15, // SIC

    // I062/015 Service Identification
    0x01,

    // I062/040 Track Number
    0x00,
    0x2A, // Track = 42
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
