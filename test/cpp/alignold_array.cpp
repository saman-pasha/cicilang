/* an over-aligned array's delete and new below macOS 10.13, in clang++'s words (1.6.164; the driver gate) */
struct alignas(64) Big { int x; ~Big() {} };
void h(Big *a) { delete[] a; }
Big *k() { return new Big[2]; }
