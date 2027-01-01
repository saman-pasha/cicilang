/* a delete of an over-aligned object below macOS 10.13, in clang++'s words (1.6.164; the driver gate) */
struct alignas(64) Big { int x; };
void f(Big *b) { delete b; }
