// namespaces in an unnamed namespace, and unnamed namespaces in a namespace: a qualified name, a using-directive, a
// using-declaration and a namespace alias find them, as [namespace.unnamed]/1 says (1.6.172)
#include <cstdio>
namespace { namespace deep { int g(int x) { return x * 3; } struct Q { int v; int m() const { return v; } }; int ob = 8; } }
namespace { namespace deep { namespace er { int t(int x) { return x + 40; } } } }
namespace n { namespace { int hid() { return 1; } namespace in { int w(int x) { return x + 10; } struct R { int v; }; } } int use() { return hid() + in::w(1); } }
namespace { int helper() { return 2; } namespace box { template <class T> T twice(T x) { return x + x; } enum E { A = 3, B }; const int k = 6; } }
namespace outer { namespace { inline namespace v2 { int h(int x) { return x - 1; } } int j(int x) { return x; } } }
using box::twice;
namespace alias = box;
using namespace deep;
int main() {
  deep::Q q{7};
  std::printf("%d %d %d %d %d\n", g(2), q.m(), deep::ob, deep::er::t(2), er::t(1));
  n::in::R r{5};
  using namespace n::in;
  R r2{6};
  std::printf("%d %d %d %d %d %d %d %d %d %d\n", n::hid(), ::helper(), n::use(), n::in::w(2), r.v + r2.v, twice(4), box::twice(1.5) > 2.9, (int)box::B, alias::k, w(0));
  std::printf("%d %d\n", outer::h(9), outer::j(2));
  return 0;
}
