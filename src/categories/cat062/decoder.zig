const std = @import("std");

const Reader = @import("../../reader.zig").Reader;
const fspec = @import("../../fspec.zig");

const items = @import("items.zig");
const uap = @import("uap.zig");

pub const Record = items.Record;

pub fn decode(data: []const u8) !Record {
    var reader = Reader.init(data);

    // Read FSPEC
    const f = try fspec.parse(&reader);

    var record = Record{
        .data_source = null,
        .service_identification = null,
        .time_of_track = null,
        .track_status = null,
        .position = null,
        .track_position_cartesian = null,
        .velocity = null,
        .track_number = null,
        .target_identification = null,
    };

    var frn: u8 = 1;

    while (frn <= uap.max_frn) {
        if (f.present(frn)) {
            std.log.debug("CAT062 FRN: {}", .{frn});

            const item = uap.itemFromFrnFast(frn);

            if (item == null) {
                return error.CAT062InvalidFRNNumber;
            }

            switch (item.?) {
                .I062_010 => {
                    record.data_source = try items.decode010(&reader);
                },
                .I062_015 => {
                    record.service_identification = try items.decode015(&reader);
                },
                .I062_070 => {
                    record.time_of_track = try items.decode070(&reader);
                },
                .I062_105 => {
                    record.position = try items.decode105(&reader);
                },
                .I062_100 => {
                    record.track_position_cartesian = try items.decode100(&reader);
                },
                .I062_185 => {
                    record.velocity = try items.decode185(&reader);
                },
                .I062_245 => {
                    record.target_identification = try items.decode245(&reader);
                },
                .I062_040 => {
                    record.track_number = try items.decode040(&reader);
                },
                .I062_080 => {
                    record.track_status = try items.decode080(&reader);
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
