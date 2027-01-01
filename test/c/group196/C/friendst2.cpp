extern "C" int printf(const char *, ...);
int f(int x) { return x + 1; } template <class T> int g(T x) { return x * 3; } namespace n { int h(int x) { return x - 1; } }
struct S { int v; static int f(int x) { return ::f(x) * 10; } template <class T> static int g(T x) { return ::g(x) + 100; } static int h(int x) { return n::h(x) * 2; } friend int p(S s) { return f(s.v) + ::f(s.v); } friend int q(S s) { return g(s.v) + ::g(s.v); } friend int r(S s) { return h(s.v) - n::h(s.v); } };
int main() { S s{ 4 }; printf("%d %d %d\n", S::f(1), S::g(2), S::h(5)); printf("%d %d %d\n", p(s), q(s), r(s)); }
