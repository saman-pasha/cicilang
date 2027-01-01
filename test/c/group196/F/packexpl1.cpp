template <class... A> int sz(A... a) { return (sizeof(a) + ... + 0); }
template <class R, class... A> R cal(R (*f)(A...), A... a) { return f(a...); }
int g(int x) { return x + 1; } int g(long x) { return x * 2; } int h(long x) { return x * 3; } int h2(long a, char b) { return a * 10 + b; } int h2(int, int) { return 0; }
extern "C" int printf(const char *, ...);
int main() { printf("%d %d %d %d %d %d %d\n", sz<long>(4), sz<long, char>(4, 5), sz<long>(4, 'c'), cal<int, long>(h, 4), cal<int, long>(g, 4), cal(h, 4L), cal<int, long, char>(h2, 4, 5)); }
