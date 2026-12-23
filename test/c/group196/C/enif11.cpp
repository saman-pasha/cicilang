// clang++'s symbols of enable_if and of pass_object_size, called by an asm label
extern "C" int printf(const char *, ...);
#define EI(c) __attribute__((enable_if(c, "")))
constexpr int five() { return 5; }
struct S { static constexpr int sf(int x) { return x; } int v; };
namespace n { constexpr int nf(int x) { return x; } const int K = 3; enum E { A, B }; int u(int x, int y) EI(x < y) EI(y) { return 11; } }
int e1(int x) EI(x == five()) { return 1; }
int e2(int x) EI(x == S::sf(1)) { return 2; }
int e3(int x) EI(x == n::nf(1)) { return 3; }
int e5(double x) EI(x > 1.5) EI(x < 2.5f) { return 5; }
int e7(int x) EI(x == n::K) { return 7; }
int e8(n::E x) EI(x == n::B) { return 8; }
int e9(const char *p) EI(__builtin_strlen(p) == 3) EI(p != nullptr) { return 9; }
int f4(int x) EI(sizeof(x) == 4 && x ? 1 : 0) { return 4; }
int f8(int x) EI((long)x > static_cast<long>(3)) { return 6; }
int g1(S s) EI(s.v == 1) { return 21; }
int g2(S *s) EI(s->v == 1 || s[0].v) { return 22; }
EI(1) int o1(int x) EI(2) { return 23; }
template <class T> int t(T x) EI(sizeof(T) == 4) { return 24; }
int sz(void *const p __attribute__((pass_object_size(1))), int k) { return (int)__builtin_object_size(p, 1) + k; }
int ae1(int) __asm__("_Z2e1Ua9enable_ifIXeqfL0p_clL_Z4fivevEEEEi"); int ae2(int) __asm__("_Z2e2Ua9enable_ifIXeqfL0p_clL_ZN1S2sfEiELi1EEEEi");
int ae3(int) __asm__("_Z2e3Ua9enable_ifIXeqfL0p_clL_ZN1n2nfEiELi1EEEEi"); int ae5(double) __asm__("_Z2e5Ua9enable_ifIXgtfL0p_Ld3ff8000000000000EEXltfL0p_Lf40200000EEEd");
int ae7(int) __asm__("_Z2e7Ua9enable_ifIXeqfL0p_L_ZN1nL1KEEEEi"); int ae8(n::E) __asm__("_Z2e8Ua9enable_ifIXeqfL0p_LN1n1EE1EEES0_");
int ae9(const char *) __asm__("_Z2e9Ua9enable_ifIXeqclL_Z16__builtin_strlenEfL0p_ELi3EEXnefL0p_LDnEEEPKc"); int aun(int, int) __asm__("_ZN1n1uEUa9enable_ifIXltfL0p_fL0p0_EXfL0p0_EEii");
int main() { S s = {1}; t(3); char b[6];
  printf("%d %d %d %d %d %d %d %d\n", ae1(0), ae2(0), ae3(0), ae5(0), ae7(0), ae8(n::A), ae9("a"), aun(4, 1));
  printf("%d %d %d %d %d %d\n", f4(2), f8(4), g1({1}), t(1), sz(b, 1), o1(1)); }
