namespace a { namespace b { int f(int); } int g(); } namespace c { int f(long); } namespace d { int f(char); }
int main() { return f(1); }
