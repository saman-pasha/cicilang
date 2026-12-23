extern "C" int printf(...);
namespace n { struct S { int k; int f() { return k; } }; S s = { 2 }; }
int main() { n::S & w = n::s; auto & s = n::s; printf("%d %d\n", n::s.k, s.f()); }
