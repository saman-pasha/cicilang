#include <cstdlib>
#include <cstring>
#include <cstdio>
struct it { int k; own char *str; }; struct vec { own struct it *items; int n; };
static void clear(it &v) noexcept { free(v.str); v = it{}; }
static void swap(it &a, it &b) noexcept { it t = move(a); a = move(b); b = move(t); }
static it take(it &v) noexcept { it t = move(v); v = it{}; return t; }
static void both(it &a, it &b) noexcept { clear(a); clear(b); }
int main() { it x = {1, strdup("a")}, y = {2, strdup("b")}; swap(x, y); puts(x.str); it z = take(x); x.str = strdup("n"); puts(z.str); both(x, y); x.str = strdup("c"); clear(z); puts(x.str); clear(x); return 0; }
