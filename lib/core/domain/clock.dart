/// "What time is it?" — injected everywhere instead of calling DateTime.now()
/// directly, so tests can pretend any day (CLAUDE.md: inject the clock).
typedef Clock = DateTime Function();
