namespace a { namespace b { struct T {}; int f(T); T t; } }
int main() { return b::f(a::b::t); }
