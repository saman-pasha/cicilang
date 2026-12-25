// THE SAME IN C++ (1.6.219)
int f(int c) { { auto s = 2; (void) s; } return s; }
int g(int c) { { auto s = 2; (void) s; } return (int) sizeof(s); }
int g1(int c) { { auto s = 2; (void) s; } int k = sizeof(s); return k; }
int g2(int c) { { int s = 2; (void) s; } int k = sizeof(s); return k; }
int g3(int c) { for (auto s = 2; s; ) break; int k = sizeof(s); return k; }
int g4(int c) { for (int s = 2; s; ) break; auto k = sizeof(s); return k; }
int g5(int c) { auto s = 2; { auto s = 3 + s; } return s; }
int main() { auto s = [](int k) { return k; }; return s(0); }
