struct X { X() = delete; X(int) {} };
struct R { X x; };
int h(R r) { (void)r; return 0; }
int main() { return h({}); }
