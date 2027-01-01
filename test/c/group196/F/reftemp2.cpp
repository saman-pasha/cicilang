struct M { const int &r = 1; };
struct H : M { int z; H(); H(int); }; H::H() { z = 1; } H::H(int) : M() {}
int main() { return 0; }
