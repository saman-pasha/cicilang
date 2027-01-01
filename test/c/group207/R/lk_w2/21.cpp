namespace a { namespace b { int f(int); } int g(); } namespace c { int f(long); }
int main() { return f(1); }
