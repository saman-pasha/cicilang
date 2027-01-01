template <class T> struct B { int g() { return later(2); } };
int later(int x) { return x; }
int main() { B<int> b; return b.g() - 2; }
