namespace a { namespace b { int f(int); } }
int main() { return b::f(1); }
