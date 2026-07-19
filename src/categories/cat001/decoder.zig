const std = @import("std");

const Reader = @import("../../reader.zig").Reader;
const fspec = @import("../../fspec.zig");

const items = @import("items.zig");
const uap = @import("uap.zig");

pub const Record = items.Record;

/// Decode one CAT001 payload
pub fn decode(data: []const u8) !Record {
    var reader = Reader.init(data);

    // Read FSPEC
    const f = try fspec.parse(&reader);

    var record = Record{
        .data_source = null,
        .target_report = null,
        .position = null,
    };

    var frn: u8 = 1;

    while (frn <= uap.max_frn) {
        if (f.present(frn)) {
            std.log.debug("CAT001 FRN: {}", .{frn});

            const item = uap.itemFromFrnFast(frn);

            switch (item.?) {
                .I001_010 => {
                    record.data_source = try items.decode010(&reader);
                },
                .I001_020 => {
                    record.target_report = try items.decode020(&reader);
                },
                .I001_040 => {
                    record.position = try items.decode040(&reader);
                },
                else => {
                    return error.UnsupportedFRN;
                },
            }
        }

        frn += 1;
    }

    return record;
}
