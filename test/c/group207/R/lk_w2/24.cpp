namespace a { namespace b { int f(int); } int g(); namespace b2 { int h() { return f(1); } } }
int main() { return 0; }
