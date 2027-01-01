struct C { operator int() const { return 1; } };
int f(long) { return 1; }
int f(unsigned long) { return 2; }
int main() { C c; return f(c); }
