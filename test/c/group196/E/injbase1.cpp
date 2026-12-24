extern "C" int printf(const char *, ...);
template <class T> struct Base { static int count; int val = 1; int get() { return val; } typedef T ty; enum { E = 4 }; Base(int v = 1) : val(v) {} static int st() { return 9; } }; template <class T> int Base<T>::count = 5;
struct Plain : Base<char> { int count = 3; Plain() : Base(7) {} int a() { return Base::count; } int b() { return Base::val; } int c() { return Base::get(); } int d() { Base::ty x = 'c'; return sizeof(x); } int e() { return Base::E; } int f() { return Base::st(); } Base *g() { return this; } int h(const Base &b) { return b.val; } };
struct Sub : Plain { int k() { return Base::count + Base::get(); } int m() { Base x(2); return x.val + this->Base::val; } };
template <class T> struct Dt : Base<int> { int z() { return Base::count; } }; struct Two : Base<long>, Plain { int q() { return Plain::Base::count; } };
int main() { Plain p; printf("%d %d %d %d %d %d %d %d\n", p.a(), p.b(), p.c(), p.d(), p.e(), p.f(), p.g()->val, p.h(p)); Sub s; printf("%d %d %d %d\n", s.k(), s.m(), Dt<char>().z(), Two().q()); }
