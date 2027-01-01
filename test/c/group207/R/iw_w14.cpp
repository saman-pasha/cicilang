extern "C" int printf(const char *, ...);
int go1() { if constexpr (sizeof(int) == 8) { int x1 = zz1; } auto f1 = [](int k1) { if constexpr (sizeof(int) == 8) return yy1; else return k1; }; auto g1 = [](auto k1) { if constexpr (sizeof(k1) == 8) return ww1; else return k1; }; return f1(0) + g1(0); }
int main() { return 0; }
