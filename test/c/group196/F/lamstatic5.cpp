extern "C" int printf(const char *, ...);
struct V { int a; int get() { return a; } };
int main() { static int t[3] = {1, 2, 3}; static V v{4}; static const char *s = "abc"; auto l = [](int i) { return t[i] + v.get() + s[0]; }; int (*p)(int) = l; auto m = [&](int i) { return t[i]; }; auto n = [=] { return v.a; }; printf("%d %d %d %d %d %d\n", l(1), p(2), m(0), n(), (int)sizeof(m), (int)sizeof(n)); return 0; }
