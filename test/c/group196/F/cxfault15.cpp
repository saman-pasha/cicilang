constexpr int pe(int i) { int a[2] = {1, 2}; const int *p = a + i; return *p; }
constexpr int x14 = pe(2);
