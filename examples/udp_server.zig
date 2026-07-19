const std = @import("std");
const net = std.Io.net;

const asterix = @import("asterix");

pub fn main(init: std.process.Init) !void {
    const address = try net.IpAddress.parse("0.0.0.0", 30001);

    const udp_socket = try net.IpAddress.bind(
        &address,
        init.io,
        .{ .protocol = .udp, .mode = .dgram, .allow_broadcast = true },
    );

    std.debug.print("ASTERIX server listening on UDP 30001\n", .{});

    var buffer: [65535]u8 = undefined;
    var write_buffer: [4096]u8 = undefined;
    var stdout_wrtiter = std.Io.File.stdout().writer(init.io, &write_buffer);
    const stdout = &stdout_wrtiter.interface;

    while (true) {
        // 5. Receive datagram packet (blocking or async dependent on I/O backend)
        // receive() populates a ReceiveResult metadata payload including the sender address
        const rx_result = try udp_socket.receive(init.io, &buffer);
        const data = buffer[0..rx_result.data.len];

        const message = asterix.decode(data) catch |err| {
            std.log.err("ASTERIX decode error: {}", .{err});

            continue;
        };

        // print json
        const options: std.json.Stringify.Options = .{ .emit_strings_as_arrays = false, .emit_null_optional_fields = false };

        const output = try std.json.Stringify.valueAlloc(init.arena.allocator(), message, options);

        try stdout.print("{s}\n", .{output});
        stdout.flush() catch {};
    }
}
