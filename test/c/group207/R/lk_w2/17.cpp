namespace a { namespace b { namespace e { int f(int); } } } namespace c { int g(); }
int main() { return c::f(1); }
