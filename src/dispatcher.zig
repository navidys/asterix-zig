const std = @import("std");

const Packet = @import("packet.zig").Packet;

const cat001 = @import("categories/cat001/decoder.zig");
// const cat021 = @import("categories/cat021/decoder.zig");
// const cat048 = @import("categories/cat048/decoder.zig");
// const cat062 = @import("categories/cat062/decoder.zig");

pub const DecodedMessage = union(enum) {
    cat001: cat001.Record,
    //    cat021: cat021.Record,
    //    cat048: cat048.Record,
    //    cat062: cat062.Record,
};

/// Dispatch ASTERIX packet to the correct decoder.
pub fn decode(
    // allocator: std.mem.Allocator,
    packet: *const Packet,
) !DecodedMessage {
    return switch (packet.category) {

        // CAT001 - Monoradar target reports
        1 => .{
            .cat001 = try cat001.decode(
                // allocator,
                packet.payload,
            ),
        },
        else => error.UnsupportedCategory,
    };
}
