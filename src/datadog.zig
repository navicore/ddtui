const std = @import("std");

// Datadog API response structures
pub const LogResponse = struct {
    meta: Meta,
    data: []LogEntry,

    pub const Meta = struct {
        page: Page,

        pub const Page = struct {
            after: []const u8,
        };
    };
};

pub const LogEntry = struct {
    attributes: Attributes,
    type: []const u8,
    id: []const u8,

    pub const Attributes = struct {
        status: []const u8,
        service: []const u8,
        tags: [][]const u8,
        timestamp: []const u8,
        host: []const u8,
        attributes: std.json.Value, // Nested attributes can vary
        message: []const u8,
    };
};

// Client for Datadog API
pub const Client = struct {
    api_key: []const u8,
    app_key: []const u8,
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator, api_key: []const u8, app_key: []const u8) Client {
        return .{
            .api_key = api_key,
            .app_key = app_key,
            .allocator = allocator,
        };
    }

    // For now, read mock data from file
    pub fn searchLogs(self: Client, query: []const u8) !std.json.Parsed(LogResponse) {
        _ = query; // Will use this when we make real API calls

        // Read mock data from test-data/mock-response.json
        const file = try std.fs.cwd().openFile("test-data/mock-response.json", .{});
        defer file.close();

        const file_size = try file.getEndPos();
        const buffer = try self.allocator.alloc(u8, file_size);
        defer self.allocator.free(buffer);

        _ = try file.readAll(buffer);

        // Parse JSON - return the Parsed wrapper to manage memory
        const parsed = try std.json.parseFromSlice(
            LogResponse,
            self.allocator,
            buffer,
            .{ .allocate = .alloc_always },
        );

        return parsed;
    }
};
