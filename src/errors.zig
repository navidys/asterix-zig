pub const Error = error{
    InvalidPacket,
    InvalidLength,
    BufferTooSmall,
    UnsupportedCategory,
    EndOfStream,
    UnsupportedFRN,
};
