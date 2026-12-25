extern "C" int printf(const char *, ...);
struct S { char c[24]; }; struct alignas(32) Al { char c; }; enum { e = sizeof(short &) };
int main() { printf("%d\n", e); }
template <class T> struct Sz { static constexpr int n = sizeof(T); enum { e = sizeof(T), al = alignof(T) }; char b[sizeof(T) + 1]; };
int more() { static_assert(Sz<S &>::n == 24 && Sz<char &&>::e == 1 && sizeof(Sz<S &>) == 25 && Sz<Al &>::al == 32); return 0; }
