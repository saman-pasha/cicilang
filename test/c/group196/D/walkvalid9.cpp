void *operator new(__SIZE_TYPE__, void *) noexcept;
struct P9 { int a, b; };
template <class T, class U> T cv(U u) { T t = (T) u; P9 p = P9{ 1, 2 }; T q[2] = { T(1), (T) u }; for (T k : q) t += k; return (T) t + (T) u; }
char16_t c16(int x) { char b9[8]; int *p9 = new (b9) int(); P9 *q9 = new (b9) P9(); __int128 z = (__int128) x + 1; char16_t c = (char16_t) z; wchar_t w = (wchar_t) x; return c 3; }
int last() { return u1; }
