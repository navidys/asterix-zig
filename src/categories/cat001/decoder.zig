const Reader = @import("../../reader.zig").Reader;
const fspec = @import("../../fspec.zig");

const items = @import("items.zig");
const uap = @import("uap.zig");

pub const Record = items.Record;

pub const Error = error{
    InvalidRecord,
};

/// Decode one CAT001 record
pub fn decode(
    data: []const u8,
) !Record {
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
            const item = uap.itemFromFrnFast(frn);

            try items.decodeItem(
                &record,
                item,
                &reader,
            );
        }

        frn += 1;
    }

    return record;
}
