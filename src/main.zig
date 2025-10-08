const std = @import("std");
const datadog = @import("datadog.zig");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    std.debug.print("ddtui - Datadog TUI\n", .{});
    std.debug.print("==================\n\n", .{});

    // Check for API keys in environment (use "test" for mock mode)
    const api_key = std.posix.getenv("DD_API_KEY") orelse "test";
    const app_key = std.posix.getenv("DD_APP_KEY") orelse "test";

    // Create Datadog client
    const client = datadog.Client.init(allocator, api_key, app_key);

    std.debug.print("Searching logs (mock mode)...\n\n", .{});

    // Search logs (using mock data)
    const parsed = try client.searchLogs("service:payment-api status:error");
    defer parsed.deinit();

    const response = parsed.value;

    // Display results
    std.debug.print("Found {} logs:\n", .{response.data.len});
    std.debug.print("─────────────────────────────────────────────────────\n", .{});

    for (response.data) |entry| {
        const attrs = entry.attributes;

        // Color code by status
        const status_color = if (std.mem.eql(u8, attrs.status, "error"))
            "\x1b[31m" // red
        else if (std.mem.eql(u8, attrs.status, "warn"))
            "\x1b[33m" // yellow
        else if (std.mem.eql(u8, attrs.status, "info"))
            "\x1b[32m" // green
        else
            "\x1b[0m"; // default

        std.debug.print("{s}{s}\x1b[0m [{s}] [{s}] {s}\n", .{
            status_color,
            attrs.timestamp,
            attrs.status,
            attrs.service,
            attrs.message,
        });
    }

    std.debug.print("─────────────────────────────────────────────────────\n", .{});
}
