// ... members of each deduced form (1.6.214)
struct S { int a; auto k() const; decltype(auto) r(); auto &q(); }; auto S::k() const { return a + 0.5; } decltype(auto) S::r() { return (a); } auto &S::q() { return a; } int main() { S s{1}; s.r() = 4; s.q()++; return s.k() * 2 - 11; }
