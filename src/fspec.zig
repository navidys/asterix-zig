const Reader = @import("reader.zig").Reader;

pub const MaxFspecBytes = 8;

pub const Fspec = struct {
    bytes: [MaxFspecBytes]u8 = undefined,
    count: usize = 0,

    /// Check if a Field Reference Number exists
    pub fn present(
        self: *const Fspec,
        frn: usize,
    ) bool {
        if (frn == 0)
            return false;

        const index = (frn - 1) / 7;
        const bit = 7 - ((frn - 1) % 7);

        if (index >= self.count)
            return false;

        return (self.bytes[index] & (@as(u8, 1) << @intCast(bit))) != 0;
    }
};

pub fn parse(reader: *Reader) !Fspec {
    var result = Fspec{};

    while (true) {
        if (result.count >= MaxFspecBytes)
            return error.TooManyFspecBytes;

        const byte = try reader.readByte();

        result.bytes[result.count] = byte;
        result.count += 1;

        // FX bit is bit 0
        const extension =
            (byte & 0x01) != 0;

        if (!extension)
            break;
    }

    return result;
}
