struct K { int f(int); void run(); }; namespace a { struct S {}; int f(S); } namespace d { template <class T> struct Wd {}; }
void K::run() { using ::a::f;
f(d::Wd<a::S>());
f(a::S());
f(1); }
namespace d { template <class Q> int f(Q); }
