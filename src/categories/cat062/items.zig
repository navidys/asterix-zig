const Reader = @import("../../reader.zig").Reader;

// Record - CAT062 record
pub const Record = struct {
    data_source: ?DataSource,

    service_identification: ?ServiceIdentification,

    time_of_track: ?TimeOfTrackInformation,

    track_status: ?TrackStatus,

    position: ?Position,

    track_position_cartesian: ?TrackPositionCartesian,

    velocity: ?Velocity,

    target_identification: ?TargetIdentification,

    track_number: ?TrackNumber,
};

pub const STI = enum(u2) {
    downlinked = 0,
    not_downlinked = 1,
    registration = 2,
    invalid = 3,
};

pub const DataSource = struct {
    sac: u8,
    sic: u8,
};

pub const TrackNumber = struct {
    value: u16,
};

pub const Position = struct {
    lat: f64,
    lon: f64,
};

pub const Velocity = struct {
    vx: i16,
    vy: i16,
};

pub const TargetIdentification = struct {
    sti: STI,
    callsign: [8]u8,
};

pub const ServiceIdentification = struct {
    value: u8,
};

pub const TimeOfTrackInformation = struct {
    raw: u32,
};

pub const TrackPositionCartesian = struct {
    x: i32, // metres
    y: i32, // metres
};

pub const TrackStatus = struct {
    confirmed: bool = false,
    coasted: bool = false,
    manoeuvre: bool = false,
    ghost: bool = false,

    // Extension fields
    emergency: bool = false,
    military: bool = false,

    raw: [3]u8 = .{ 0, 0, 0 },
    length: usize = 0,
};

pub fn decode010(reader: *Reader) !DataSource {
    return .{
        .sac = try reader.readByte(),
        .sic = try reader.readByte(),
    };
}

pub fn decode015(reader: *Reader) !ServiceIdentification {
    return .{
        .value = try reader.readByte(),
    };
}

pub fn decode070(reader: *Reader) !TimeOfTrackInformation {
    return .{
        .raw = try reader.readU24(),
    };
}

pub fn decode080(reader: *Reader) !TrackStatus {
    var result = TrackStatus{};

    var index: usize = 0;

    while (true) {
        const byte = try reader.readByte();

        if (index < result.raw.len) {
            result.raw[index] = byte;
        }

        index += 1;

        switch (index) {

            // First octet
            1 => {
                result.confirmed =
                    (byte & 0x80) != 0;

                result.coasted =
                    (byte & 0x40) != 0;

                result.manoeuvre =
                    (byte & 0x20) != 0;

                result.ghost =
                    (byte & 0x10) != 0;
            },

            // Second octet
            2 => {
                result.emergency =
                    (byte & 0x80) != 0;

                result.military =
                    (byte & 0x40) != 0;
            },

            else => {},
        }

        // FX bit = bit 1
        const fx =
            (byte & 0x01) != 0;

        if (!fx)
            break;
    }

    result.length = index;

    return result;
}

pub fn decode105(reader: *Reader) !Position {
    const lat_raw = try reader.readI32();
    const lon_raw = try reader.readI32();

    return .{
        .lat = @as(f64, @floatFromInt(lat_raw)) * 180.0 / 2147483648.0,

        .lon = @as(f64, @floatFromInt(lon_raw)) * 180.0 / 2147483648.0,
    };
}

pub fn decode100(reader: *Reader) !TrackPositionCartesian {
    const x = try reader.readI24();
    const y = try reader.readI24();

    return .{
        .x = x,
        .y = y,
    };
}

pub fn decode185(reader: *Reader) !Velocity {
    return .{
        .vx = try reader.readI16(),
        .vy = try reader.readI16(),
    };
}

pub fn decode245(reader: *Reader) !TargetIdentification {
    const first = try reader.readByte();
    const sti: STI = @enumFromInt(first >> 6);

    var result = TargetIdentification{
        .sti = sti,
        .callsign = undefined,
    };

    var bits: u64 = 0;

    // 6 bytes contain 48 bits
    for (0..6) |_| {
        bits = (bits << 8) |
            @as(u64, try reader.readByte());
    }

    for (0..8) |i| {
        const shift =
            @as(u6, 42 - @as(u6, @intCast(i * 6)));

        const value: u6 =
            @intCast((bits >> shift) & 0x3F);

        result.callsign[i] = try decodeChar(value);
    }

    return result;
}

pub fn decode040(reader: *Reader) !TrackNumber {
    return .{
        .value = try reader.readU16(),
    };
}

fn decodeChar(value: u8) !u8 {
    return switch (value) {
        0 => ' ',

        // A-Z
        1...26 => 'A' + (value - 1),

        // Reserved values
        27...47 => ' ',

        // 0-9
        48...57 => '0' + (value - 48),

        // Reserved
        58...63 => ' ',
        else => return error.InvalidChar,
    };
}
