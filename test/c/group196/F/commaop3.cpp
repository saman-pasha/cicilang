extern "C" int printf(const char *, ...);
struct T { int v; T(int x = 0) : v(x) { printf("+%d ", v); } T(const T &o) : v(o.v) { printf("c%d ", v); } T(T &&o) : v(o.v) { o.v = -1; printf("m%d ", v); } T &operator=(const T &o) { v = o.v; printf("=%d ", v); return *this; } T &operator=(T &&o) { v = o.v; o.v = -2; printf("M%d ", v); return *this; } ~T() { printf("-%d ", v); } }; T f(int x) { T t(x); return t; }
int main() { { T b = (T(2), T(3)); printf("| "); } printf("\n"); { T a(1); T b = (a.v++, a); printf("| "); T c((T(4), f(5))); printf("| "); } printf("\n"); return 0; }
