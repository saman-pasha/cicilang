#include <string.h>
#include <stdio.h>
struct S { const char *p; int n; };
static size_t strlen(const S &s) { return s.n; }
size_t (*g2)(const char *) = strlen;
size_t (*g)(const S &) = strlen;
size_t (*ga)(const char *) = &strlen;
struct T { size_t (*f)(const char *) = strlen; size_t (*h)(const S &) = strlen; };
size_t ap(size_t (*f)(const char *), const char *s) { return f(s); }
size_t (*pick())(const char *) { return strlen; }
int main() { size_t (*p)(const char *) = strlen; size_t (*q)(const S &) = strlen; S s{"abc", 7}; T t; size_t (*r)(const char *); r = strlen;
  size_t (*arr[2])(const char *) = {strlen, &strlen};
  printf("%zu %zu %zu %zu %zu %zu %zu %zu %zu %zu %zu %zu %zu\n", g2("ab"), g(s), ga("abcd"), p("abc"), q(s), t.f("a"), t.h(s), ap(strlen, "abcde"), pick()("abcdef"), r("x"), arr[0]("xy"), arr[1]("xyz"), static_cast<size_t (*)(const char *)>(strlen)("12345678")); }
