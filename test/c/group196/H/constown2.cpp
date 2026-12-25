#include <cstdio>
#include <cstdlib>
#include <cstring>
struct it { int k; own char *str; };
struct A { mutable own it *items; own it *more; int n; void f() const noexcept { free(items[1].str); items[1].str = nullptr; } };
int main() { A a = {(it *)calloc(2, sizeof(it)), nullptr, 2}; if (!a.items) return 1; a.items[1].str = strdup("a"); a.f(); free(a.items); return 0; }
