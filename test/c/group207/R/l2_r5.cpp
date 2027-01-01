#include <cstdio>
namespace n1 {
namespace a { struct path { class iterator; iterator b() const; }; class path::iterator { public: int s = 2; }; path::iterator path::b() const { return iterator(); } }
namespace b { struct path { class iterator; iterator b() const; }; class path::iterator { public: int s = 4; }; path::iterator path::b() const { return iterator(); } }
int go() { a::path p; b::path q; return p.b().s * 10 + q.b().s; }
}
namespace n2 {
namespace a { struct path { class iterator; iterator *b() const; }; class path::iterator { public: int s = 2; }; path::iterator *path::b() const { return new iterator(); } }
namespace b { struct path { class iterator; iterator *b() const; }; class path::iterator { public: int s = 4; }; path::iterator *path::b() const { return new iterator(); } }
int go() { a::path p; b::path q; auto x = p.b(); auto y = q.b(); int k = x->s * 10 + y->s; delete x; delete y; return k; }
}
namespace n3 {
namespace a { struct path { class iterator; }; class path::iterator { public: int s = 2; int g() const; }; int path::iterator::g() const { return s; } }
namespace b { struct path { class iterator; }; class path::iterator { public: int s = 4; int g() const; }; int path::iterator::g() const { return s; } }
int go() { a::path::iterator i; b::path::iterator j; return i.g() * 10 + j.g(); }
}
namespace n4 {
namespace a { struct path { class iterator { public: int s = 2; int g() const; }; }; int path::iterator::g() const { return s; } }
namespace b { struct path { class iterator { public: int s = 4; int g() const; }; }; int path::iterator::g() const { return s; } }
int go() { a::path::iterator i; b::path::iterator j; return i.g() * 10 + j.g(); }
}
namespace n5 {
namespace a { struct path { int k = 1; class iterator; iterator b() const; }; class path::iterator { public: int s = 2; int g() const { return s; } }; path::iterator path::b() const { return iterator(); } }
namespace b { struct path { int k = 3; class iterator; iterator b() const; }; class path::iterator { public: int s = 4; int g() const { return s; } }; path::iterator path::b() const { return iterator(); } }
int go() { a::path p; b::path q; a::path::iterator i = p.b(); b::path::iterator j = q.b(); return i.g() * 10 + j.g(); }
}
namespace n6 {
namespace a { struct path { class iterator; iterator b() const; }; class path::iterator { public: int s = 2; }; path::iterator path::b() const { return iterator(); } }
namespace b { struct path { class iterator; iterator b() const; }; class path::iterator { public: int s = 4; }; path::iterator path::b() const { return iterator(); } }
int go() { a::path p; b::path q; a::path::iterator i = p.b(); b::path::iterator j = q.b(); return i.s * 10 + j.s; }
}
namespace n7 {
namespace a { struct path { class iterator; iterator b() const; static int n; template <class T> struct In { T g(); static int h; struct D { int q(); }; }; }; class path::iterator { public: int s = 2; int g() const; iterator(); ~iterator(); static int c; }; path::iterator path::b() const { return iterator(); } int path::iterator::g() const { return s + c; } path::iterator::iterator() { } path::iterator::~iterator() { c++; } int path::iterator::c = 1; int path::n = 5; template <class T> T path::In<T>::g() { return 3; } template <class T> int path::In<T>::h = 6; template <class T> int path::In<T>::D::q() { return 7; } }
namespace b { struct path { class iterator; iterator b() const; static int n; template <class T> struct In { T g(); static int h; struct D { int q(); }; }; }; class path::iterator { public: int s = 4; int g() const; iterator(); ~iterator(); static int c; }; path::iterator path::b() const { return iterator(); } int path::iterator::g() const { return s + c; } path::iterator::iterator() { } path::iterator::~iterator() { c++; } int path::iterator::c = 2; int path::n = 15; template <class T> T path::In<T>::g() { return 13; } template <class T> int path::In<T>::h = 16; template <class T> int path::In<T>::D::q() { return 17; } }
int go() { a::path p; b::path q; int k = p.b().g() * 1 + q.b().g() * 2 + a::path::n + b::path::n + a::path::iterator::c + b::path::iterator::c * 2; a::path::In<int> i; b::path::In<int> j; a::path::In<int>::D d; b::path::In<int>::D e; return k + i.g() + j.g() + a::path::In<int>::h + b::path::In<int>::h + d.q() + e.q(); }
}
namespace n8 {
struct path { template <class T> struct In { struct D { int q(); }; }; }; template <class T> int path::In<T>::D::q() { return 7; } int go() { path::In<int>::D d; return d.q(); }
}
namespace n9 {
struct path { template <class T> struct In { int q(); }; }; template <class T> int path::In<T>::q() { return 7; } int go() { path::In<int> d; return d.q(); }
}
namespace n10 {
struct path { template <class T> struct In { static int h; }; }; template <class T> int path::In<T>::h = 6; int go() { return path::In<int>::h; }
}
namespace n11 {
namespace b { struct path { template <class T> struct In { static int h; }; }; template <class T> int path::In<T>::h = 6; } int go() { return b::path::In<int>::h; }
}
namespace n12 {
namespace a { struct path { template <class T> struct In { static int h; }; }; template <class T> int path::In<T>::h = 5; } namespace b { struct path { template <class T> struct In { static int h; }; }; template <class T> int path::In<T>::h = 6; } int go() { return b::path::In<int>::h * 10 + a::path::In<int>::h; }
}
namespace n13 {
template <class U> struct path { template <class T> struct In { struct D { int q(); }; }; }; template <class U> template <class T> int path<U>::In<T>::D::q() { return 7; } int go() { path<char>::In<int>::D d; return d.q(); }
}
namespace n14 {
template <class U> struct path { template <class T> struct In { struct D { int q(); static int w; struct E { U r(T); }; }; }; }; template <class U> template <class T> int path<U>::In<T>::D::q() { return 7 + w; } template <class U> template <class T> int path<U>::In<T>::D::w = 2; template <class U> template <class T> U path<U>::In<T>::D::E::r(T t) { return t + 1; } int go() { path<char>::In<int>::D d; path<int>::In<char>::D::E e; return d.q() * 10 + e.r(3); }
}
namespace n15 {
namespace n1 { namespace a{ inline namespace v1{ namespace fs{ inline int f(){return 1;} } } } namespace fs=a::fs; int go(){ return fs::f(); } }
namespace n4 { namespace a{ inline namespace v1{ namespace fs{ inline int f(){return 4;} } } } namespace b { namespace q = a::fs; int g() { return q::f(); } } int go(){ return b::g() * 10 + b::q::f(); } }
int go() { return n1::go() * 100 + n4::go(); }
}
namespace n16 {
namespace n1 { namespace a{ namespace fs{ inline int f(){return 1;} } } namespace fs=a::fs; int go(){ return fs::f(); } }
namespace n4 { namespace a{ namespace fs{ inline int f(){return 4;} } } namespace b { namespace q = a::fs; int g() { return q::f(); } } int go(){ return b::g() * 10 + b::q::f(); } }
int go() { return n1::go() * 100 + n4::go(); }
}
namespace n17 {
namespace n1 { namespace a{ namespace fs{ inline int f(){return 1;} } } } namespace n4 { namespace a{ namespace fs{ inline int f(){return 4;} } } namespace b { namespace q = a::fs; int g() { return q::f(); } } int go(){ return b::q::f(); } }
int go() { return n4::go(); }
}
namespace n18 {
namespace n1 { namespace fs{ inline int f(){return 1;} } } namespace n4 { namespace fs{ inline int f(){return 4;} } namespace q = fs; } namespace n5 { namespace fs{ inline int f(){return 5;} } namespace q = fs; }
int go() { return n4::q::f() * 10 + n5::q::f(); }
}
namespace n19 {
namespace a { struct path { class iterator; iterator b() const; }; class path::iterator { public: int s = 2; int g() const; }; path::iterator path::b() const { return iterator(); } int path::iterator::g() const { return s; } }
namespace b { struct path { class iterator; iterator b() const; }; class path::iterator { public: int s = 4; int g() const; }; path::iterator path::b() const { return iterator(); } int path::iterator::g() const { return s; } }
int go() { a::path p; b::path q; return p.b().g() * 10 + q.b().g(); }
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
  printf(" = %d\n", n13::go());
  printf(" = %d\n", n14::go());
  printf(" = %d\n", n15::go());
  printf(" = %d\n", n16::go());
  printf(" = %d\n", n17::go());
  printf(" = %d\n", n18::go());
  printf(" = %d\n", n19::go());
}
