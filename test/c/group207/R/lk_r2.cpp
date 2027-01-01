extern "C" int printf(const char *, ...);
namespace a { struct S; template <class T> struct Wa { T t; }; }
namespace a { namespace b { struct T; template <class T> struct Wb { T t; }; } }
namespace a { namespace b { namespace e { struct X; template <class T> struct We { T t; }; } } }
namespace c { struct U; template <class T> struct Wc { T t; }; }
namespace d { struct V; template <class T> struct Wd { T t; }; }
 struct G; template <class T> struct Wg { T t; }; 
namespace a { struct S {  }; inline S s; }
namespace a { namespace b { struct T {  }; inline T t; } }
namespace c { struct U { friend int h(const U &) { return 1; } }; inline U u; }
 struct G : ::a::S {  }; inline G g; 
namespace d { struct V : ::G { friend int f(const V &) { return 2; } operator int() const { return 1; } }; inline V v; }
namespace a { namespace b { namespace e { struct X : ::a::S { friend int h(const X &, int) { return 3; } operator int() const { return 1; } }; inline X x; } } }
namespace a { namespace b { namespace e {
inline int h(long) { return 4; }
} } }
inline int f(::c::U) { return 5; }
inline int h(const long &, int) { return 6; }
namespace d {
inline int f(::G) { return 7; }
}
namespace a { namespace b {
using namespace ::d;
inline void run1() {
  printf("- ");
  {
  printf("- ");
  }
  printf("- ");
  printf("\n"); }
} }
namespace a {
inline int h(::G) { return 8; }
inline int h(const ::a::b::T &) { return 9; }
}
namespace a { namespace b {
inline int f(const ::a::b::T &, int) { return 10; }
inline int f(...) { return 11; }
} }
using namespace ::a::b::e;
inline void run2() {

  { int (*pf)(long) = h; printf("%d ", pf(1L)); } //c
  printf("%d ", ::a::b::f(::c::u)); //c
  {
  printf("- ");
    {
  printf("- ");
  printf("- ");
  printf("- ");
    }
  printf("- ");
  }
  printf("%d ", h(::c::U())); //c
  printf("\n"); }
namespace d {
using namespace ::a::b::e;
struct K3 {  void run() {
  printf("%d ", ::a::h(::g)); //c
  printf("- ");
  {
    printf("%d ", h('c')); //c
  printf("- ");
  }
  printf("- ");
  printf("\n"); } };
}
namespace d {
inline int h(::G) { return 13; }
inline int h(char) { return 14; }
}
namespace a { namespace b { namespace e {
template <class Q> int h(const Q &) { return 15; }
inline int f(const int &) { return 16; }
} } }
namespace c {
inline int h(::a::b::e::X) { return 17; }
inline int f(::a::b::e::X) { return 18; }
}
namespace c {
struct K4 { int h(int) { return 19; } void run() {
  printf("%d ", f(::a::b::e::x)); //c
  {

  printf("- ");
    printf("%d ", (h)(1.5)); //c
    printf("%d ", h(1)); //c
  }
  printf("- ");
  printf("\n"); } };
}
namespace a { namespace b { namespace e {
inline void run5() {

  printf("%d ", f(1.5)); //c
  {
    namespace al21 = ::d;
    printf("%d ", b::f(::a::b::e::X())); //c
    printf("%d ", f('c')); //c
    printf("%d ", h(::Wg<::a::b::e::X>())); //c
    {
      using namespace ::a::b;
  printf("- ");
  printf("- ");
    }
    printf("%d ", b::f(::c::u)); //c
  }
  printf("- ");
  printf("\n"); }
} } }
namespace a {
namespace al22 = ::d;
template <class Q> auto tr6(const Q &x, int) -> decltype(h(x)) { return h(x); }
template <class Q> int tr6(const Q &, ...) { return -1; }
}
int main() {
  ::a::b::run1();
  ::run2();
  ::d::K3().run();
  ::c::K4().run();
  ::a::b::e::run5();
  printf("%d ", ::a::tr6(::a::b::e::x, 0)); //c
  printf("%d ", ::a::tr6(::a::b::e::X(), 0)); //c
  printf("%d ", ::a::tr6(::a::b::Wb<::a::b::T>(), 0)); //c
  printf("%d ", ::a::tr6(1L, 0)); //c
  printf("\n");
}
