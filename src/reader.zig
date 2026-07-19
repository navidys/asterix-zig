const std = @import("std");

pub const Reader = struct {
    buffer: []const u8,
    pos: usize,

    pub fn init(buffer: []const u8) Reader {
        return .{
            .buffer = buffer,
            .pos = 0,
        };
    }

    pub fn eof(self: *const Reader) bool {
        return self.pos >= self.buffer.len;
    }

    pub fn remaining(self: *const Reader) usize {
        return self.buffer.len - self.pos;
    }

    pub fn position(self: *const Reader) usize {
        return self.pos;
    }

    pub fn seek(self: *Reader, pos: usize) !void {
        if (pos > self.buffer.len)
            return error.EndOfStream;

        self.pos = pos;
    }

    pub fn skip(self: *Reader, count: usize) !void {
        try self.seek(self.pos + count);
    }

    pub fn peekByte(self: *const Reader) !u8 {
        if (self.pos >= self.buffer.len)
            return error.EndOfStream;

        return self.buffer[self.pos];
    }

    pub fn readByte(self: *Reader) !u8 {
        const value = try self.peekByte();
        self.pos += 1;
        return value;
    }

    pub fn readU16(self: *Reader) !u16 {
        const bytes = try self.readSlice(2);
        return std.mem.readInt(u16, bytes[0..2], .big);
    }

    pub fn readU24(self: *Reader) !u32 {
        const b = try self.readSlice(3);

        return (@as(u32, b[0]) << 16) |
            (@as(u32, b[1]) << 8) |
            @as(u32, b[2]);
    }

    pub fn readU32(self: *Reader) !u32 {
        const bytes = try self.readSlice(4);
        return std.mem.readInt(u32, bytes[0..4], .big);
    }

    pub fn readI8(self: *Reader) !i8 {
        const bytes = try self.readSlice(1);
        return std.mem.readInt(i8, bytes[0..1], .big);
    }

    pub fn readI16(self: *Reader) !i16 {
        const bytes = try self.readSlice(2);
        return std.mem.readInt(i16, bytes[0..2], .big);
    }

    pub fn readI24(self: *Reader) !i32 {
        const raw = try self.readU24();

        // Sign extend 24-bit to 32-bit
        if ((raw & 0x800000) != 0) {
            return @bitCast(raw | 0xFF000000);
        }

        return @intCast(raw);
    }

    pub fn readI32(self: *Reader) !i32 {
        const bytes = try self.readSlice(4);
        return std.mem.readInt(i32, bytes[0..4], .big);
    }

    pub fn readSlice(self: *Reader, len: usize) ![]const u8 {
        if (self.remaining() < len)
            return error.EndOfStream;

        const slice = self.buffer[self.pos .. self.pos + len];
        self.pos += len;
        return slice;
    }
};
