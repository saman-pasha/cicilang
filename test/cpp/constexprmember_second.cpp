struct S { static constexpr int x{3}; static constexpr int y = 2, z; };
int main() { return S::x; }
