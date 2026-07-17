const std = @import("std");

pub const Writer = struct {
    buffer: []u8,
    pos: usize,

    pub fn init(buffer: []u8) Writer {
        return .{
            .buffer = buffer,
            .pos = 0,
        };
    }

    pub fn position(self: *const Writer) usize {
        return self.pos;
    }

    pub fn remaining(self: *const Writer) usize {
        return self.buffer.len - self.pos;
    }

    pub fn written(self: *const Writer) []const u8 {
        return self.buffer[0..self.pos];
    }

    pub fn seek(self: *Writer, pos: usize) !void {
        if (pos > self.buffer.len)
            return error.EndOfStream;

        self.pos = pos;
    }

    pub fn skip(self: *Writer, count: usize) !void {
        try self.seek(self.pos + count);
    }

    pub fn writeByte(self: *Writer, value: u8) !void {
        if (self.remaining() < 1)
            return error.EndOfStream;

        self.buffer[self.pos] = value;
        self.pos += 1;
    }

    pub fn writeU16(self: *Writer, value: u16) !void {
        if (self.remaining() < 2)
            return error.EndOfStream;

        std.mem.writeInt(u16, self.buffer[self.pos..][0..2], value, .big);
        self.pos += 2;
    }

    pub fn writeU24(self: *Writer, value: u32) !void {
        if (self.remaining() < 3)
            return error.EndOfStream;

        self.buffer[self.pos + 0] = @intCast((value >> 16) & 0xff);
        self.buffer[self.pos + 1] = @intCast((value >> 8) & 0xff);
        self.buffer[self.pos + 2] = @intCast(value & 0xff);

        self.pos += 3;
    }

    pub fn writeU32(self: *Writer, value: u32) !void {
        if (self.remaining() < 4)
            return error.EndOfStream;

        std.mem.writeInt(u32, self.buffer[self.pos..][0..4], value, .big);
        self.pos += 4;
    }

    pub fn writeSlice(self: *Writer, data: []const u8) !void {
        if (self.remaining() < data.len)
            return error.EndOfStream;

        @memcpy(
            self.buffer[self.pos .. self.pos + data.len],
            data,
        );

        self.pos += data.len;
    }
};
