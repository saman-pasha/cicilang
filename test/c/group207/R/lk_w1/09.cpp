namespace a { namespace b { struct T {}; int f(T); T t; } }
namespace c { using namespace a; int g() { return b::f(a::b::t); } } namespace c { int g2() { return b::f(a::b::t); } } int g3() { return b::f(a::b::t); }
