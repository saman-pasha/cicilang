extern "C" int printf(const char *, ...);
struct D { int k; constexpr D(int k) : k(k) {} ~D() { printf("~%d ", k); } }; const D ds[2] = {1, 2}; const D d1 = 3;
int main() { return 0; }
