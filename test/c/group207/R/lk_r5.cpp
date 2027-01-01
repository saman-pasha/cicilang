extern "C" int printf(const char *, ...);
namespace a { struct S; template <class T> struct Wa { T t; }; }
namespace a { namespace b { struct T; template <class T> struct Wb { T t; }; } }
namespace a { namespace b { namespace e { struct X; template <class T> struct We { T t; }; } } }
namespace c { struct U; template <class T> struct Wc { T t; }; }
namespace d { struct V; template <class T> struct Wd { T t; }; }
 struct G; template <class T> struct Wg { T t; }; 
namespace a { struct S {  }; inline S s; }
namespace a { namespace b { struct T {  }; inline T t; } }
namespace c { struct U {  }; inline U u; }
 struct G { friend int f(const G &) { return 1; } }; inline G g; 
namespace d { struct V : ::c::U { friend int h(const V &, int) { return 2; } }; inline V v; }
namespace a { namespace b { namespace e { struct X : ::G {  }; inline X x; } } }
namespace a { namespace b {
inline int h(::G) { return 3; }
inline int f(::a::S, int = 0) { return 4; }
} }
namespace a { namespace b {
inline int h(int) { return 5; }
} }
namespace d {
template <class Q> auto tr1(const Q &x, int) -> decltype(h(x)) { return h(x); }
template <class Q> int tr1(const Q &, ...) { return -1; }
}
namespace d { inline namespace v1 {
template <class Q> int h(const Q &) { return 6; }
inline int f(const char &, int) { return 7; }
} }
namespace c {
inline int h(double) { return 8; }
template <class Q> int h(const Q &) { return 9; }
}
namespace a { namespace {
inline int f(const char &, int) { return 10; }
inline int h(int) { return 11; }
} }
namespace c {
using namespace ::d::v1;
inline void run2() {
  printf("%d ", f(::g)); //c
  {
    printf("%d ", h(::c::U())); //c
  printf("- ");
  }
  printf("%d ", h(1.5)); //c
  printf("\n"); }
}
namespace c {
inline int h(const ::a::S &) { return 12; }
inline int h(const ::a::b::e::X &, int = 0) { return 13; }
}
namespace a {
inline int f(::c::U) { return 14; }
}
namespace {
inline int h(const ::a::b::T &) { return 15; }
inline int f(const ::c::U &) { return 16; }
}
inline int h(::a::b::T) { return 17; }
inline int h(::d::V) { return 18; }
namespace a {
using ::d::v1::h; //u
inline void run3() {
  printf("- ");
  printf("- ");
  {
    using namespace ::c;
  printf("- ");
  printf("- ");
  printf("- ");
    {
      namespace al19 = ::d;
  printf("- ");
    }
  printf("- ");
  }
  printf("- ");
  printf("\n"); }
}
namespace a { namespace b { namespace e {
using namespace ::d::v1;
inline void run4() {
  using ::a::b::f; //u
  printf("%d ", ::a::f(::c::U())); //c
  {
    printf("%d ", b::h(::G())); //c
    { int (*pf)(int) = ::a::b::h; printf("%d ", pf(1)); } //c
  }
  printf("%d ", h(1)); //c
  printf("\n"); }
} } }
namespace a { namespace {
inline int h(::a::b::T) { return 20; }
} }
inline int f(const char *, int = 0) { return 21; }
namespace a { namespace b {
inline void run5() {
  using ::a::f; //u
  printf("%d ", h(1)); //c
  printf("\n"); }
} }
using ::a::b::e::h; //u
inline void run6() {
  printf("- ");
  printf("- ");
  printf("- ");
  printf("\n"); }
namespace d {
inline int h(const ::a::S &, int = 0) { return 22; }
inline int f(const ::d::V &) { return 23; }
}
namespace a {
inline int h(const ::a::b::T &) { return 24; }
}
int main() {
  printf("%d ", ::d::tr1(::g, 0)); //c
  printf("%d ", ::d::tr1(::c::u, 0)); //c
  printf("%d ", ::d::tr1(::a::b::Wb<int>(), 0)); //c
  printf("%d ", ::d::tr1(1L, 0)); //c
  printf("\n");
  ::c::run2();
  ::a::run3();
  ::a::b::e::run4();
  ::a::b::run5();
  ::run6();
}
