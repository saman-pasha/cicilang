extern "C" int printf(const char *, ...);
struct D { int k; constexpr D(int k) : k(k) {} ~D() { printf("~%d ", k); } };
const D a1[2] = {1, 2}; D a2[2] = {3, 4}; const D a3[] = {5}; static const D a4[1] = {D(6)}; namespace n { const D a5[2] = {7, 8}; } const D d6 = 9;
struct W { static const D a6[1]; }; const D W::a6[1] = {10}; const D a7[1][2] = {{11, 12}};
int main() { static const D s[2] = {20, 21}; const D l[2] = {30, 31}; return 0; }
