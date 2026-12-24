[[nodiscard]] void vv();
__attribute__((warn_unused_result)) void v2(int);
[[nodiscard]] void v3() {}
struct S { [[nodiscard]] void m(); [[nodiscard("x")]] int k(); };
void f(S s) { vv(); v2(1); v3(); s.m(); s.k(); }
