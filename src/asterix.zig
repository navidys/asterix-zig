const std = @import("std");

const packet = @import("packet.zig");
const dispatcher = @import("dispatcher.zig");

pub const Packet = packet.Packet;
pub const DecodedMessage = dispatcher.DecodedMessage;

/// Decode a complete ASTERIX packet.
pub fn decode(data: []const u8) !DecodedMessage {
    var pkt = try packet.parse(data);
    const message = try dispatcher.decode(&pkt);

    return message;
}

/// Encode a packet.
pub fn encode(
    allocator: std.mem.Allocator,
    pkt: Packet,
) ![]u8 {
    return packet.encode(allocator, pkt);
}
