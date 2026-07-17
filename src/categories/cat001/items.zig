const DataItem = @import("uap.zig").DataItem;
const Reader = @import("../../reader.zig").Reader;

// DataSource 001/010
pub const DataSource = struct {
    sac: u8,
    sic: u8,
};

// Position I001/040 - Measured Position in Polar Coordinates
pub const Position = struct {
    range: f32,
    azimuth: f32,
};

// TargetReport I001/020 - Target Report Descriptor
pub const TargetReport = struct {
    simulated: bool,
    @"test": bool,
};

// Record - CAT001 record
pub const Record = struct {
    data_source: ?DataSource,

    target_report: ?TargetReport,

    position: ?Position,
};

pub fn decodeItem(record: *Record, item: ?DataItem, reader: *Reader) !void {
    switch (item.?) {
        .I001_010 => {
            record.data_source = try decode010(reader);
        },
        .I001_020 => {
            record.target_report = try decode020(reader);
        },
        .I001_040 => {
            record.position = try decode040(reader);
        },
        else => {
            return error.UnsupportedFRN;
        },
    }
}

fn decode010(reader: *Reader) !DataSource {
    return .{
        .sac = try reader.readByte(),
        .sic = try reader.readByte(),
    };
}

fn decode020(reader: *Reader) !TargetReport {
    const value = try reader.readByte();

    return .{
        .simulated = (value & 0x80) != 0,
        .@"test" = (value & 0x40) != 0,
    };
}

fn decode040(reader: *Reader) !Position {
    const range = try reader.readU16();
    const azimuth = try reader.readU16();

    return .{
        .range = @floatFromInt(range),
        .azimuth = @floatFromInt(azimuth),
    };
}
