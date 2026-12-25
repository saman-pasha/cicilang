// references and pointers to structs with own fields, each field freed by its struct's own name
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct S { own char *a; own char *c; int k; void fill(const char *t) noexcept { std::free(a); a = strdup(t); } int len() noexcept { return a ? (int)std::strlen(a) : 0; }
  void clear() noexcept { std::free(a); a = nullptr; std::free(c); c = nullptr; } };
static void show(S &s) noexcept { std::printf("%s %d\n", s.a ? s.a : "-", s.len()); }
static void two(int c) noexcept { S s = {}, t = {}; S &q = c ? s : t; q.a = strdup("one"); char *b = q.a; show(q); std::puts(b); q.fill("two"); show(s); show(t); std::free(s.a); std::free(t.a); }
static void heap(int c) noexcept { own S *h = new S{}; S s = {}; S *q = c ? h : &s; q->fill("heap"); show(*q); show(*h); h->clear(); s.clear(); delete h; }
static void one() noexcept { S s = {}; S &q = s; q.fill("ref"); char *b = s.a; std::printf("%s %d\n", b, q.len()); q.clear(); show(s); }
int main() { two(0); two(1); heap(0); heap(1); one(); return 0; }
