#include <cstdio>
struct S { const char *n; S(const char *n) : n(n) {} ~S() { std::puts(n); } };
struct P { int v; ~P() { std::printf("P%d\n", v); } };
[[clang::no_destroy]] S a("a");
__attribute__((no_destroy)) S b("b");
[[clang::always_destroy]] S c("c");
S d("d");
[[clang::no_destroy]] P p1 = {1}; P p2 = {2}; [[clang::no_destroy]] P p3[2] = {{3}, {4}}; P p4[2] = {{5}, {6}};
struct W { [[clang::no_destroy]] static S s; static S t; [[clang::no_destroy]] inline static S u{"u"}; inline static S v{"v"}; }; S W::s("s"); S W::t("t");
namespace n { __attribute__((no_destroy)) S e("e"); static S f("f"); }
void g() { [[clang::no_destroy]] static S x("x"); static S y("y"); static __attribute__((always_destroy)) S z("z"); [[clang::no_destroy]] static P w = {7}; }
int main() { g(); std::puts("main"); }
