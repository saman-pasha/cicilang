struct S { int z; };
int f() { const S ar[2] = {{1}, {2}}; const int is[2] = {3, 4}; int n = 0; for (auto c : ar) { c.z++; n += c.z; } for (auto i : is) { i *= 2; n += i; } return n; }
int main() { return f(); }
