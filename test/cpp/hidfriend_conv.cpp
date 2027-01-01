struct H { int v; H(int x) : v(x) {} friend int peek(const H &); };
int main() { return peek(5); }
int peek(const H &h) { return h.v; }
