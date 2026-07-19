const std = @import("std");
const asterix = @import("asterix");

const testing = std.testing;

test "cat001" {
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

    const message = try asterix.decode(&cat001_packet);

    try testing.expectEqual(1, message.cat001.data_source.?.sac);
    try testing.expectEqual(21, message.cat001.data_source.?.sic);
    try testing.expectEqual(true, message.cat001.target_report.?.simulated);
    try testing.expectEqual(false, message.cat001.target_report.?.@"test");
}
