<!-- ghmig:moved -->
> **This repository has moved to [https://git.navicore.tech/navicore/ddtui](https://git.navicore.tech/navicore/ddtui).**
>
> The GitHub copy is archived and no longer maintained.

# ddtui

A fast terminal user interface for Datadog log searching.

## Motivation

The Datadog web UI can be slow for common log search workflows. `ddtui` provides a keyboard-driven TUI optimized for the typical search pattern:
- Select index
- Filter by service
- Enter search query
- Choose time range
- Toggle Flex tier (cheaper storage)

## Status

🚧 **Early Development** - Building the MVP

## Roadmap

- [ ] Phase 1: Basic Datadog API authentication
- [ ] Phase 2: Simple log query (hardcoded params)
- [ ] Phase 3: Display results in terminal
- [ ] Phase 4: Add TUI interface with libvaxis
- [ ] Phase 5: Interactive query builder
- [ ] Phase 6: Configuration file support

## Requirements

- Zig 0.13.0 or later
- Datadog API key and Application key

## Building

```bash
zig build
```

## Running

```bash
# Set your Datadog credentials
export DD_API_KEY="your-api-key"
export DD_APP_KEY="your-application-key"

# Run
zig build run
```

## License

MIT