#include <cstdio>
namespace n1 {
namespace n { template <class T> struct W { T t; W(T t) : t(t) { } W(T t, int) : t(t) { } }; template <class T> W(T, int) -> W<long>; int go() { W w(1, 2); W v(3); return sizeof(w.t) + v.t; } }
namespace m { template <class T> struct W { T t; W(T t) : t(t) { } W(T t, int) : t(t) { } }; template <class T> W(T, int) -> W<char>; int go() { W w(1, 2); W v(3); return sizeof(w.t) + v.t; } }
int go() { n::W u(4); m::W z(5, 1); return n::go() + u.t + 20 * (m::go() + sizeof(z.t)); }
}
namespace n2 {
namespace n { template <class T> struct W { T t; W(T t) : t(t) { } W(T t, int) : t(t) { } }; template <class T> W(T, int) -> W<long>; int go() { W w(1, 2); W v(3); return sizeof(w.t) + v.t; } }
template <class T> struct W { T t; W(T t) : t(t) { } W(T t, int) : t(t) { } }; template <class T> W(T, int) -> W<char>; int gp() { W w(1, 2); W v(3); return sizeof(w.t) + v.t; }
int go() { n::W u(4); W z(5, 1); return n::go() + u.t + 20 * (gp() + sizeof(z.t)); }
}
namespace n3 {
namespace n { template <class T> struct W { T t; W(T t) : t(t) { } W(T t, int) : t(t) { } }; W(const char *) -> W<int>; namespace k { template <class T> struct W { T t; template <class U> W(U u) : t(u) { } }; template <class T> W(T) -> W<T>; W(char) -> W<short>; } int go() { W w("a" ? 1 : 2); k::W v('a'); k::W u(2.5); return sizeof(w.t) + sizeof(v.t) * 10 + sizeof(u.t) * 20; } }
int go() { return n::go(); }
}
namespace n4 {
namespace n { template <class T> struct W { T t; W(T t) : t(t) { } }; namespace k { template <class T> struct W { T t; template <class U> W(U u) : t(u) { } }; template <class T> W(T) -> W<T>; W(char) -> W<short>; } int go() { k::W v('a'); return sizeof(v.t); } }
int go() { return n::go(); }
}
namespace n5 {
namespace n { namespace k { template <class T> struct W { T t; template <class U> W(U u) : t(u) { } }; template <class T> W(T) -> W<T>; W(char) -> W<short>; } int go() { k::W v('a'); return sizeof(v.t); } }
int go() { return n::go(); }
}
namespace n6 {
namespace n { template <class T> struct W { T t; W(T t) : t(t) { } }; namespace k { template <class T> struct W { T t; template <class U> W(U u) : t(u) { } }; template <class T> W(T) -> W<T>; W(char) -> W<short>; } }
int go() { n::k::W v('a'); return sizeof(v.t); }
}
namespace n7 {
namespace n { template <class T> struct W { T t; W(T t) : t(t) { } int f() { return 1; } }; namespace k { template <class T> struct W { T t; template <class U> W(U u) : t(u) { } int f() { return 2; } }; template <class T> W(T) -> W<T>; } }
int go() { n::k::W v('a'); n::W u('a'); n::k::W<int> w(1); return v.f() * 100 + u.f() * 10 + w.f(); }
}
namespace n8 {
namespace n { template <class T> struct W { T t; W(T t) : t(t) { } int f() { return 1; } }; } namespace k { template <class T> struct W { T t; template <class U> W(U u) : t(u) { } int f() { return 2; } }; template <class T> W(T) -> W<T>; }
int go() { k::W v('a'); n::W u('a'); k::W<int> w(1); return v.f() * 100 + u.f() * 10 + w.f(); }
}
namespace n9 {
namespace k { template <class T> struct W { T t; template <class U> W(U u) : t(u) { } }; template <class T> W(T) -> W<T>; W(char) -> W<short>; int go() { W v('a'); W u(2.5); return sizeof(v.t) * 10 + sizeof(u.t); } }
int go() { return k::go(); }
}
namespace n10 {
namespace k { template <class T> struct W { T t; template <class U> W(U u) : t(u) { } }; template <class T> W(T) -> W<T>; W(char) -> W<short>; } int go() { k::W v('a'); k::W u(2.5); return sizeof(v.t) * 10 + sizeof(u.t); }
}
namespace n11 {
template <class T> struct W { T t; template <class U> W(U u) : t(u) { } }; template <class T> W(T) -> W<T>; W(char) -> W<short>; int go() { W v('a'); W u(2.5); return sizeof(v.t) * 10 + sizeof(u.t); }
}
namespace n12 {
namespace n { template <class T> struct W { T t; W(T t) : t(t) { } }; } namespace k { template <class T> struct W { T t; template <class U> W(U u) : t(u) { } }; template <class T> W(T) -> W<T>; W(char) -> W<short>; } int go() { k::W v('a'); k::W u(2.5); return sizeof(v.t) * 10 + sizeof(u.t); }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
  printf(" = %d\n", n7::go());
  printf(" = %d\n", n8::go());
  printf(" = %d\n", n9::go());
  printf(" = %d\n", n10::go());
  printf(" = %d\n", n11::go());
  printf(" = %d\n", n12::go());
}
