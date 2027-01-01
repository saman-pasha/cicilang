#include <print>
#include <cstdio>
#include <algorithm>
#include <string>
#include <concepts>
#include <iterator>
namespace n1 {
int go() { std::print("{} {}\n", 3, "x"); return 0; }
}
namespace n2 {
int go() { std::string s("abc"); int n = 0; const char *b = s.c_str(); std::ranges::for_each(b, b + 3, [&](char c) { n += c; }); std::ranges::for_each(s, [&](char &c) { n++; }); printf("%d\n", n); return 0; }
}
namespace n3 {
int go() { int n = 0; auto f = [&](char c) { n += c; }; typedef decltype(f) F; printf("%d%d%d%d\n", std::copy_constructible<F>, std::indirectly_unary_invocable<F, const char *>, std::indirectly_unary_invocable<F, std::projected<const char *, std::identity>>, std::invocable<F &, const char &>); return 0; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
}
