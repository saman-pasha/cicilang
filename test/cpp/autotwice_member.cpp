struct S { auto g(int x) { if (x) return 1u; return 2; } };
int main() { return (int)S().g(1); }
