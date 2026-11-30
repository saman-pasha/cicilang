struct S { int v; void set() { v = 1; } };
int main() { const S s{}; s.set(); return 0; }
