// an auto over an object whose declaration defines its enumeration or its class is of that type (1.6.196)
extern "C" int printf(const char *, ...);
enum e { e1 = 6 } o = e1; enum class s : char { a = 3 } so = s::a; struct Q { int a; } q = {3}; enum e f() { return e1; } int over(enum e) { return 1; } int over(int) { return 2; }
int main() { auto g = o; enum e k = o; auto h = so; auto d = q; auto *p = &o; auto i = f(); s j = h; printf("%d %d %d %d %d %d %d %d %d\n", g, k, (int) h, d.a, *p, i, over(g), (int) sizeof(h), (int) (j == s::a)); }
