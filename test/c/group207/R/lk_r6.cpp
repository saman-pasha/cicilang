extern "C" int printf(const char *, ...);
namespace a { struct S; template <class T> struct Wa { T t; }; }
namespace a { namespace b { struct T; template <class T> struct Wb { T t; }; } }
namespace a { namespace b { namespace e { struct X; template <class T> struct We { T t; }; } } }
namespace c { struct U; template <class T> struct Wc { T t; }; }
namespace d { struct V; template <class T> struct Wd { T t; }; }
 struct G; template <class T> struct Wg { T t; }; 
namespace a { struct S {  }; inline S s; }
namespace a { namespace b { struct T {  }; inline T t; } }
namespace c { struct U { operator int() const { return 1; } }; inline U u; }
 struct G : ::a::S { operator int() const { return 1; } }; inline G g; 
namespace d { struct V : ::G { friend int h(const V &, int) { return 1; } }; inline V v; }
namespace a { namespace b { namespace e { struct X : ::a::b::T { friend int f(const X &, int) { return 2; } }; inline X x; } } }
namespace a {
inline void run1() {

  printf("- ");
  printf("- ");
  {
    using namespace ::c;
  printf("- ");
    {
  printf("- ");
  printf("- ");
    }
  printf("- ");
  }
  printf("- ");
  printf("\n"); }
}
namespace {
template <class Q> int h(Q) { return 3; }
}
namespace d {
template <class Q> auto tr2(const Q &x, int) -> decltype(f(x)) { return f(x); }
template <class Q> int tr2(const Q &, ...) { return -1; }
}
namespace a {
template <class Q> int f(Q) { return 4; }
}
namespace a { namespace b { namespace e {
inline int f(::a::b::T, int = 0) { return 5; }
} } }
namespace d { inline namespace v1 {
inline int f(const ::a::b::e::X &, int = 0) { return 6; }
inline int f(const ::a::S &) { return 7; }
} }
namespace a { namespace b {

inline void run3() {
  printf("%d ", h(::a::S())); //c
  printf("- ");
  printf("%d ", h(::c::u)); //c
  {
  printf("- ");
  printf("- ");
  printf("- ");
    {
      using namespace ::d::v1;
  printf("- ");
  printf("- ");
    }
  printf("- ");
  }
  { int (*pf)(int) = ::a::f; printf("%d ", pf(1)); } //c
  printf("\n"); }
} }
namespace a { namespace b {
inline int f(const char *) { return 8; }
} }
namespace a { namespace b { namespace e {
using namespace ::d;
inline void run4() {

  printf("- ");
  printf("- ");
  printf("\n"); }
} } }
namespace al9 = ::d::v1;
template <class Q> auto tr5(const Q &x, int) -> decltype(h(x)) { return h(x); }
template <class Q> int tr5(const Q &, ...) { return -1; }
namespace c {
struct K6 {  void run() {
  using ::d::f; //u
  printf("- ");
  printf("\n"); } };
}
namespace c {
template <class Q> int h(Q) { return 11; }
inline int h(const ::a::b::T &) { return 12; }
}
namespace a { namespace {
inline int h(const ::a::b::e::X &) { return 13; }
template <class Q> int h(const Q &) { return 14; }
} }
int main() {
  ::a::run1();
  printf("%d ", ::d::tr2(::a::b::t, 0)); //c
  printf("%d ", ::d::tr2(::c::U(), 0)); //c
  printf("%d ", ::d::tr2(::d::Wd<int>(), 0)); //c
  printf("%d ", ::d::tr2(1L, 0)); //c
  printf("\n");
  ::a::b::run3();
  ::a::b::e::run4();
  printf("%d ", ::tr5(::G(), 0)); //c
  printf("%d ", ::tr5(::a::S(), 0)); //c
  printf("%d ", ::tr5(::a::Wa<::G>(), 0)); //c
  printf("%d ", ::tr5(1.5, 0)); //c
  printf("\n");
  ::c::K6().run();
}
