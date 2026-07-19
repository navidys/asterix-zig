const std = @import("std");

const Error = @import("errors.zig").Error;

pub const Packet = struct {
    /// ASTERIX Category
    category: u8,

    /// Total packet length including CAT and LEN
    length: u16,

    /// Bytes after the 3-byte header
    payload: []const u8,
};

/// Parse one ASTERIX packet from memory.
pub fn parse(data: []const u8) Error!Packet {
    std.log.debug("packet received size={}", .{data.len});

    if (data.len < 3)
        return error.BufferTooSmall;

    const length = std.mem.readInt(u16, data[1..3], .big);

    std.log.debug("packet received length={}", .{length});

    if (length < 3)
        return error.InvalidLength;

    if (length > data.len)
        return error.InvalidLength;

    return Packet{
        .category = data[0],
        .length = length,
        .payload = data[3..length],
    };
}
