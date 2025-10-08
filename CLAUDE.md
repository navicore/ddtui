# CLAUDE.md - Development Notes for ddtui

## Project Overview

**ddtui** is a terminal user interface (TUI) for Datadog log searching, built in Zig. The goal is to provide a fast, keyboard-driven alternative to the Datadog web UI for common log search workflows.

## Current Status

### ✅ Completed (Session 2025-10-07)

1. **Project Structure**
   - Initialized Zig project in `/Users/navicore/git/navicore/ddtui`
   - Created `src/main.zig` - entry point with API key validation
   - Created `src/datadog.zig` - Datadog API client and data structures
   - Created `test-data/mock-response.json` - Mock API response for development

2. **Core Functionality**
   - JSON parsing of Datadog logs API response format
   - Proper memory management using `std.json.parseFromSlice` with `.allocate = .alloc_always`
   - Color-coded log display (red=error, yellow=warn, green=info)
   - Mock data reading from file (no network calls yet)

3. **Working Demo**
   ```bash
   cd /Users/navicore/git/navicore/ddtui
   zig build run
   ```
   Output shows 5 mock payment-api logs with color coding.

### 📋 Next Steps (Work Computer Session)

1. **Get Real Datadog Credentials**
   - Generate API key from Datadog console
   - Generate Application key from Datadog console
   - Set environment variables:
     ```bash
     export DD_API_KEY="your-api-key"
     export DD_APP_KEY="your-application-key"
     ```

2. **Implement Real HTTP Client**
   - Replace mock file reading with HTTPS requests to Datadog API
   - Endpoint: `https://api.datadoghq.com/api/v2/logs/events/search`
   - Method: POST
   - Headers:
     - `DD-API-KEY: <api_key>`
     - `DD-APPLICATION-KEY: <app_key>`
     - `Content-Type: application/json`

3. **Build Query Request Body**
   Your typical search parameters:
   - **Index**: e.g., "main"
   - **Service**: e.g., "payment-api" (tag filter: `service:payment-api`)
   - **Query text**: free-form search string
   - **Time range**: e.g., "Last 4h" (converted to from/to timestamps)
   - **Storage tier**: "flex" or "standard" (query parameter)

   Example request body:
   ```json
   {
     "filter": {
       "query": "service:payment-api status:error",
       "from": "2025-10-07T06:00:00Z",
       "to": "2025-10-07T10:00:00Z",
       "indexes": ["main"]
     },
     "options": {
       "tier": "flex"
     },
     "page": {
       "limit": 50
     }
   }
   ```

4. **Integration Tasks**
   - Update `src/datadog.zig` Client.searchLogs() to make real HTTP requests
   - Use `std.http.Client` for HTTPS
   - Parse query parameters from command-line args or config
   - Test against dev Datadog environment

5. **Future Enhancements**
   - Add TUI with libvaxis for interactive interface
   - Query builder UI
   - Saved queries
   - Configuration file support

## Technical Details

### Datadog Logs API Response Format

```json
{
  "meta": {
    "page": {
      "after": "pagination_cursor"
    }
  },
  "data": [
    {
      "type": "log",
      "id": "log_id",
      "attributes": {
        "timestamp": "2025-10-07T10:23:45.123Z",
        "status": "error",
        "service": "payment-api",
        "host": "prod-server-01",
        "message": "Transaction failed: insufficient funds",
        "tags": ["env:production", "version:1.2.3"],
        "attributes": { /* custom fields */ }
      }
    }
  ]
}
```

### Key Zig Learning Points

1. **JSON Parsing Memory Management**
   - Must use `.allocate = .alloc_always` to copy strings from source buffer
   - Call `defer parsed.deinit()` to clean up allocated memory
   - Without this, strings are invalidated when source buffer is freed

2. **Error Handling**
   - Functions return `!Type` for error unions
   - Use `try` to propagate errors up the call stack
   - Use `defer` for cleanup that must run regardless of errors

3. **Zig 0.15 API**
   - You're running Zig 0.15.1
   - Some APIs differ from older tutorials/docs

## Files Reference

- **`src/main.zig`** - Entry point, displays logs
- **`src/datadog.zig`** - API client, JSON structs
- **`src/root.zig`** - Library module (not currently used)
- **`test-data/mock-response.json`** - Mock Datadog API response
- **`build.zig`** - Build configuration
- **`README.md`** - User-facing documentation

## Related Project Files

See `/Users/navicore/git/navicore/learn-zig/datadog-tui.md` for full project design and feature roadmap.

## Resources

- Datadog Logs API: https://docs.datadoghq.com/api/latest/logs/
- Datadog Log Search Guide: https://docs.datadoghq.com/logs/guide/access-your-log-data-programmatically/
- Zig std.http.Client: https://ziglang.org/documentation/master/std/#std.http.Client
- Zig std.json: https://ziglang.org/documentation/master/std/#std.json

## Development Commands

```bash
# Build
zig build

# Run
zig build run

# Run with custom API keys
DD_API_KEY=xxx DD_APP_KEY=yyy zig build run

# Test
zig build test

# Clean
rm -rf zig-cache zig-out
```

## Notes for Next Session

- The mock data works perfectly - JSON parsing is solid
- Key challenge will be constructing the HTTP request correctly
- Pay attention to Datadog API documentation for query syntax
- Consider starting with a simple hardcoded query before adding interactivity
- The flex tier parameter might be in different places depending on API version

## Context for Claude

When resuming this project:
1. User works for a call center SaaS company using Datadog
2. Primary use case: quickly search logs by index, service, text, time range, and flex tier
3. Mock data is working; next step is real HTTP integration
4. User is learning Zig while building this practical tool
5. Eventually will add TUI (libvaxis) but focusing on CLI functionality first
