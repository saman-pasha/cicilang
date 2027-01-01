// namespaces that declare one name -- two namespaces, their nested ones, a namespace in a namespace of another's name, the global one, operators and templates of one name (1.6.171): each function is declared or defined once and used once, so that the unit names its symbol;
// test/symnet.sh lists the symbols of the unit, which the driver gate holds to clang++'s, test/cpp/symnet.syms
namespace a { int f(int); int g(int x) { return x; } struct S { int m(); }; int obj; namespace in { int f(int); int g(int x) { return x; } } }
namespace b { int f(int); int g() { return f(1); } struct S { int m(); }; int obj; namespace in { int f(int); int g(int x) { return x + 1; } } int h(S *, a::S *); }
namespace c { namespace a { int f(int); } int f(long); int f(int); int k() { return f(1) + f(2L) + a::f(3); } }
int f(int); int g(int x) { return f(x); }
int operator+(a::S, b::S); namespace b { int operator+(S, S); int op() { S s; a::S t; return (s + s) + h(&s, &t); } }
template<class T> T tf(T v) { return v; } namespace a { template<class T> T tf(T v) { return v; } } namespace b { template<class T> T tf(T v) { return v; } }
int main() { a::S s; b::S t; return (s + t) + a::f(1) + b::g() + a::g(2) + s.m() + t.m() + a::obj + b::obj + a::in::f(1) + a::in::g(1) + b::in::f(1) + b::in::g(1) + c::k() + g(1) + b::op() + tf(1) + a::tf(1) + b::tf(1) + b::tf(1.5) + (int)a::tf(2.5); }
