// An exception out of a noexcept function calls clang++'s `__clang_call_terminate', a linkonce_odr hidden helper of the unit
// (1.6.165; the driver gate, on Linux and on Apple's arm64, with no header): test/cpp/run/nxterminate.cpp runs it
void thrower(int x) { if (x > 0) throw x; }
int guarded(int x) noexcept { thrower(x); return x + 1; }
struct Box { int v; ~Box() noexcept { } };
int boxed(int x) noexcept { Box b{x}; thrower(x); return b.v; }
int main(int argc, char **) { return guarded(0) + boxed(0) + guarded(argc); }
