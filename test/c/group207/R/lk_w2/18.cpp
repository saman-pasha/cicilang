namespace a { namespace b { int f(int); } int g(); } namespace c { int g(); }
int main() { return a::f(1); }
