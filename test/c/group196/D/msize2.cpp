extern "C" int printf(const char *, ...);
struct Q { int a[4]; char p[3]; long l; }; struct C { short s; int m() { return 0; } }; namespace n { struct P { double d; }; } typedef Q TQ;
int b[sizeof(Q::a) / sizeof(int)]; char g[sizeof(Q::p)]; static_assert(sizeof(Q::l) == 8, ""); template <class T> int f() { return sizeof(T::p); }
int main() { printf("%zu %zu %zu %zu %zu %d\n", sizeof(Q::p), sizeof Q::a, sizeof(n::P::d), sizeof(TQ::l), sizeof(C::s), f<Q>()); printf("%zu %zu\n", sizeof b, sizeof g); decltype(Q::l) v = 5; printf("%ld\n", v); }
