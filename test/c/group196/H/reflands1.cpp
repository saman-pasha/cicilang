// pointers given through references: a parameter's borrow, a local's own pointer, a swap, static storage, new memory, an array's element
#include <cstdio>
#include <cstdlib>
#include <cstring>
static const char *g = "g";
struct S { const char *s; int *p; };
static void set(const char *&r, const char *s) { r = s; }
static void lit(const char *&r) { r = "lit"; }
static void skip(const char *&p) { while (*p == ' ') ++p; }
static void word(const char *&p, const char *&w) { skip(p); w = p; while (*p && *p != ' ') p++; }
static void swp(const char *&a, const char *&b) { const char *t = a; a = b; b = t; }
static void make(char *&r) { r = static_cast<char *>(std::malloc(4)); if (!r) std::exit(1); std::strcpy(r, "new"); }
static void nul(char *&r) { r = nullptr; }
template <class T> static void put(T &d, const T &s) { d = s; }
int main() {
    char b[8] = " ab cd"; const char *p = nullptr; set(p, b); std::puts(p); lit(p); std::puts(p);
    const char *q = b, *w = nullptr; word(q, w); std::printf("%c%s\n", w[0], q); const char *x = "x", *y = "y"; swp(x, y); std::printf("%s%s\n", x, y);
    char *m = nullptr; make(m); std::puts(m); std::free(m); nul(m); int i = 3; int *ip = nullptr; int *&r = ip; r = &i; std::printf("%d\n", *ip);
    int *a[2] = {nullptr, nullptr}; int *&e = a[1]; e = &i; std::printf("%d\n", *a[1]); S s{}; const char *&sr = s.s; sr = b; std::puts(s.s); const char *&gr = g; gr = "h"; std::puts(g);
    int *c = nullptr; put(c, ip); std::printf("%d\n", *c); { int in = 4; int *k = nullptr; int *&kr = k; kr = &in; std::printf("%d\n", *k); }
    return 0;
}
