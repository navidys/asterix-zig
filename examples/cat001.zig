const std = @import("std");

const asterix = @import("asterix");

const cat001_packet = [_]u8{
    0x01, // CAT001
    0x00, 0x0B, // Length

    0xE0, // FSPEC

    // I001/010
    0x01,
    0x15,

    // I001/020
    0x80,

    // I001/040
    0x12,
    0x34,
    0x56,
    0x78,
};

pub fn main(init: std.process.Init) !void {
    var write_buf: [4096]u8 = undefined;
    var stdout_wrtiter = std.Io.File.stdout().writer(init.io, &write_buf);
    const stdout = &stdout_wrtiter.interface;

    const message = try asterix.decode(&cat001_packet);

    // print json
    const options: std.json.Stringify.Options = .{ .emit_strings_as_arrays = false, .emit_null_optional_fields = false, .whitespace = .indent_4 };

    const output = try std.json.Stringify.valueAlloc(init.arena.allocator(), message, options);

    try stdout.print("{s}\n", .{output});
    stdout.flush() catch {};
}
