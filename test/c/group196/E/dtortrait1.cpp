#include <type_traits>
#include <utility>
struct NC { NC(int) {} }; struct H { NC n; }; struct ND { ~ND() = delete; }; struct G { ND d; }; struct RF { int &r; }; class PV { ~PV(); }; struct CM { const int c; }; struct OK { int a; ~OK() {} }; struct DM { int a = 1; const int c = 2; };
template <class T> constexpr bool dc = std::is_default_constructible<T>::value; template <class T> constexpr bool de = std::is_destructible<T>::value;
#include <cstdio>
int main() { std::printf("%d%d%d%d%d%d%d%d%d%d%d%d\n", dc<NC>, dc<H>, dc<ND>, dc<G>, dc<RF>, dc<PV>, dc<CM>, dc<OK>, dc<DM>, dc<int>, dc<int &>, dc<OK[2]>);
  std::printf("%d%d%d%d%d%d%d%d%d%d%d%d%d%d\n", de<NC>, de<H>, de<ND>, de<G>, de<RF>, de<PV>, de<OK>, de<int>, de<int &>, de<void>, de<int()>, de<int[]>, de<ND[2]>, de<OK[3]>);
  std::printf("%d%d%d%d%d\n", std::is_nothrow_destructible<OK>::value, std::is_trivially_destructible<OK>::value, std::is_trivially_destructible<NC>::value, std::is_copy_constructible<ND>::value, std::is_constructible<NC, int>::value); }
