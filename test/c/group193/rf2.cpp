int i4 = 4; double e4 = 2.5; int &h(int) { return i4; } double &h(char) { return e4; }
int main() { int &z = h('c'); return z; }
