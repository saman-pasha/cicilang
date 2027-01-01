#include <string.h>
#include <stdio.h>
struct S { const char *p; int n; };
size_t strlen(const S &s) { return s.n; }
namespace n { size_t (*g2)(const char *) = strlen; size_t (*g)(const S &) = ::strlen; }
template <class T> size_t len(size_t (*f)(T), T t) { return f(t); }
int main() { S s{"abc", 7}; auto l = [](size_t (*f)(const char *)) { return f("hello"); }; static size_t (*st)(const char *) = strlen; size_t (&rf)(const char *) = strlen;
 printf("%zu %zu %zu %zu %zu %zu\n", n::g2("a"), n::g(s), l(strlen), st("ab"), rf("abc"), len<const char *>(strlen, "abcd")); }
