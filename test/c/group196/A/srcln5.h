#include <cstdio>
#include <source_location>


inline int bl(int l = __builtin_LINE()) { return l; }
inline int here() { return __builtin_LINE(); }
inline int here2() { return bl(); }
inline int here3() { return bl(
  __builtin_LINE()); }
constexpr int c1 = __builtin_LINE();
template <class T> int tl(T) { return __builtin_LINE() + (int)sizeof(T); }
struct S { int a = __builtin_LINE(); int m() { return __LINE__; } int d(int x = __builtin_LINE()) { return x; } };
inline unsigned sl(std::source_location s = std::source_location::current()) { return s.line(); }
inline unsigned sl2() { return sl(); }
inline auto lam = [] { return __builtin_LINE(); };
