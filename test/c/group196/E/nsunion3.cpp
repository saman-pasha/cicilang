extern "C" int printf(const char *, ...);
#include <typeinfo>
namespace a { union V { int k; }; int h(V v) { return v.k; } namespace in { union V { char z[5]; }; int s() { return sizeof(V) + sizeof(a::V); } } } namespace b { union V { long q; int z() { return 9; } }; union W; union W *wp; union W { int t; }; }
template <class X> int tz() { return sizeof(X); }
int main() { a::V v = { 3 }; b::V w = { 4 }; static b::W t = { 6 }; b::wp = &t; printf("%d %d %d %d %d %d %d\n", h(v), a::in::s(), w.z(), b::wp->t, tz<a::V>(), tz<a::in::V>(), tz<b::V>()); printf("%s %s %s\n", typeid(a::V).name(), typeid(a::in::V).name(), typeid(b::W).name()); }
