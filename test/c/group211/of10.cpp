extern "C" int printf(const char *, ...);
struct T { int v; };
int t(T x) { return x.v; }
int main() { int t(T); printf("%d %d\n", t(T{4}), ::t(T{5})); }
