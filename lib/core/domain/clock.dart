/// "What time is it?" — injected everywhere instead of calling DateTime.now()
/// directly, so tests can pretend any day (the clock is injected).
typedef Clock = DateTime Function();
