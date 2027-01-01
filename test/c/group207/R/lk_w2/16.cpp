namespace a { namespace b { int f(int); } } namespace c { int g(); }
int main() { return c::f(1); }
