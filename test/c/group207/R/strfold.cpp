extern "C" int printf(const char *, ...);
struct V { const char *p; int n; constexpr V(const char *q) : p(q), n(0) { while (q[n]) n++; } };
constexpr V v1{"hello" + 2};
const V v2{"hello" + 1};
V v3{"hello" + 1};
constexpr const char *v4 = "hello" + 1;
constexpr V v5[2] = {"hello" + 1, "x"};
struct S {
    static constexpr V a{"hello" + 3};
};
const wchar_t *w = &L"xy"[1];
char c = "abc"[1];
bool b = "abc" + 1;
int main() {
    static constexpr V w2{"hello" + 1};
    constexpr V w3{"hello" + 1};
    printf("%d %d %d %d %d %d %d\n", v1.n, v2.n, v3.n, v5[0].n, S::a.n, w2.n, w3.n);
    printf("%s %s %s %s %s %s %s %s\n", v1.p, v2.p, v3.p, v4, v5[0].p, S::a.p, w2.p, w3.p);
    printf("%d %c %d\n", (int)*w, c, b);
}
