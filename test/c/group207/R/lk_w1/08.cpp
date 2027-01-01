namespace a { namespace b { struct T {}; int f(T); T t; } namespace e { int g() { return b::f(b::t); } } }
namespace c { int g() { return b::f(a::b::t); } }
