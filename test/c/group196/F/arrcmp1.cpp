int a[2], b[2]; int c3[3];
bool f(bool c, int *p) { return (c ? a : p) == b; }
bool g() { return a == b; }
bool h(bool c) { return (c ? a : c3) == b; }
