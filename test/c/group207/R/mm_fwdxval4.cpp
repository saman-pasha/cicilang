extern "C" int printf(const char *, ...);
#include <utility>
struct S { int v; S(int x) : v(x) {} }; struct R { S a; const S c; }; R mk(int x) { return R{S(1), S(2)}; } const S cm() { return S(1); }
template <class U> constexpr int cat(U &&) { return std::is_lvalue_reference_v<U> * 2 + std::is_const_v<std::remove_reference_t<U>>; } template <class U> constexpr int cu() { return std::is_lvalue_reference_v<U> * 2 + std::is_const_v<std::remove_reference_t<U>>; }
template <class... U> int cats(U &&...u) { return (0 + ... + cat(std::forward<U>(u))); } template <class... U> int cus(U &&...u) { return (0 + ... + cu<U>()); } template <class U> int c1(U &&u) { return cat(std::forward<U>(u)); } template <class U> int c2(U &&u) { return cu<U>(); }
int main() { const S k(3); printf("%d%d%d%d %d%d%d%d %d%d%d%d\n", cats(mk(1).c), cus(mk(1).c), c1(mk(1).c), c2(mk(1).c), cats(std::move(k)), cus(std::move(k)), c1(std::move(k)), c2(std::move(k)), cats(cm()), cus(cm()), c1(cm()), c2(cm())); }
