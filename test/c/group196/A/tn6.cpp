// the names that a template's definition finds: a using in a block, a base's, an unnamed namespace's, the item's own, a later member
#include <cstdio>
#include <cstddef>
int blockext = 5;
namespace far { int deep = 4; int call(int x) { return x + 1; } struct K { static int z; enum { inside = 6 }; }; int K::z = 8; namespace in { int most = 2; } }
struct Base { int basem = 3; int bf() { return 1; } enum { be = 9 }; };
template <class T> int a1(T t) { using namespace far; return deep + call(2) + (int)t; }
template <class T> int a2(T t) { struct L : Base { int g() { return basem + bf() + be; } }; L l; return l.g() + (int)t; }
template <class T> int a3(T t) { using far::deep; using far::call; return deep + call(1) + (int)t; }
template <class T> int a4(T t) { namespace q = far::in; return q::most + (int)t; }
template <class T> int a5(T t) { using far::in::most; auto f = [=](int k) { return k + most; }; return f(1) + (int)t; }
template <class T> struct B0 { int hid = 5; int hf() { return 2; } };
template <class T> struct D0 : B0<T> { using B0<T>::hid; int g() { return hid + this->hf(); } };
struct D1 : B0<int> { template <class U> int g(U u) { return hid + hf() + (int)u; } };
struct Outer { static const int os = 11; enum E { oe = 12 }; struct In { template <class U> int g(U u) { return os + oe + (int)u; } }; template <class U> struct Tin { int h() { return os + oe; } }; };
template <class T> struct Later { int g() { return after + fn(1); } int after = 1; int fn(int x) { return x; } };
template <class T> int a6(T t) { goto out; out: return __LINE__ > 0 ? (int)t : 0; }
template <class T, int N> int a8(T (&arr)[N]) { int s = 0; for (int i = 0; i < N; ++i) s += arr[i]; switch (int q = s) { case 0: return q; default: return q + N; } }
template <class T> int a9(T t) { if (int w = (int)t) return w; else return w + 1; }
template <class T> int b2(T t) { auto [x, y] = t; return x + y; }
template <class T> int b4(T t) { return blockext + (int)t; }
template <class T> int b6(T t) { return printf("%d %s\n", (int)t, __func__) > 0 ? 1 : 0; }
template <class T> int b7(T) { return far::K::inside + far::K::z; }
struct P { int a, b; };
enum class Col { red, green };
template <class T> int b8(T t) { using enum Col; return t == red ? 1 : 2; }
namespace o { inline namespace v1 { int inl = 3; } namespace { int hidden = 4; } struct T1 { int z; }; int operator+(T1 a, int b) { return a.z + b; } }
namespace o { template <class T> int e1(T t) { return inl + hidden + (int)t; } }
extern "C" { int cfun(int x) { return x; } extern int cobj; int cobj = 6; }
template <class T> int e3(T t) { return cfun(3) + cobj + (int)t; }
struct W { int a = init_a(); static int init_a() { return 1; } template <class T> int k(T t) { return a + init_a() + hid + (int)t; } private: int hid = 2; };
template <class T> auto lamb = [](T x) { return x + 1; };
template <class T> int e5(T t) { return lamb<T>(t) + [&]<class Q>(Q q) { return q + t; }(3); }
struct Rec { int one; int two; };
template <class T> int c3() { return (int)offsetof(Rec, two) + (int)__builtin_offsetof(T, one); }
namespace { namespace deepq { int dq = 6; } using namespace deepq; }
template <class T> int none(T t) { return dq + (int)t; }
int main() {
  int arr[3] = {1, 2, 3};
  printf("%d %d %d %d %d\n", a1(1), a2(2), a3(3), a4(4), a5(5));
  printf("%d %d %d %d\n", D0<int>().g(), D1().g(1), Outer::In().g(2), Outer::Tin<int>().h());
  printf("%d %d %d %d %d\n", Later<int>().g(), a6(1), a8(arr), a9(0), b2(P{1, 2}));
  printf("%d %d %d %d\n", b4(1), b6(1), b7(1), b8(Col::green));
  printf("%d %d %d %d\n", o::e1(1), e3(3), W().k(1), e5(4));
  printf("%d\n", c3<Rec>());
}
