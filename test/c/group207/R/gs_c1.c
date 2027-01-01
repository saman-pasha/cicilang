#include <stdio.h>
static const long double a1_1 = (-(__int128)(10LL)) - (2147483648L * 1e10L);
static const long double a2_1 = (-(__int128)(10LL)) - 5.0L;
static const long double a3_1 = 2147483648L * 1e10L;
static const double a4_1 = (__int128)7 * 1.5;
static const long double a5_1 = 7LL - (2147483648L * 1e10L);
static const char c1_1 = (char)(-(2147483648L * 1e10L));
static const char c2_1 = (char)((-(__int128)(10LL)) - 5.0L);
static const long long l1_1 = (long long)((-(__int128)(10LL)) - 5.0L);
static const unsigned char u1_1 = (unsigned char)((long long)3 >= ((_Bool)1 ? 4294967295.0f : 5612824710595022837UL));
int main_1(void) { printf("%La %La %La %a %La %d %d %lld %d\n", a1_1, a2_1, a3_1, a4_1, a5_1, c1_1, c2_1, l1_1, u1_1); return 0; }
static const int c1_2 = (1 ? 2 : (10UL / 0UL));
static const int c2_2 = (4503599627370496ULL * (__int128)(5LL)) ? 3 : (int)(10UL / 0UL);
static const double d1_2 = 1 ? 2.5f : 3.0;
static const unsigned char u1_2 = ((_Bool)0 || (signed char)127) == ((4503599627370496ULL * (__int128)(5LL)) ? (+16777217.0f) : (10UL / 0UL));
static const int c3_2 = (1.5 ? 2.25 : 1) > 2 ? 7 : 8;
static const unsigned u2_2 = (1 ? -1 : 0U) > 0;
static const long double l1_2 = 0 ? 1 : 2.5L;
static const long l2_2 = (long)(0 ? 1.0 : 1e10);
int main_2(void) { printf("%d %d %a %d %d %u %La %ld\n", c1_2, c2_2, d1_2, u1_2, c3_2, u2_2, l1_2, l2_2); return 0; }
static const char c1_3 = (char)(-(2147483648L * 1e10L)), c2_3 = (char)1e10L, c3_3 = (char)-3.9L, c4_3 = (char)300.0L;
static const unsigned u1_3 = (unsigned)-5.0L, u2_3 = (unsigned)1e30L, u3_3 = (unsigned)7.9L; static const long l1_3 = (long)1e300L, l2_3 = (long)-1e300L, l3_3 = (long)9.9e17L;
static const unsigned long long ull_3 = (unsigned long long)2e19L, ul2_3 = (unsigned long long)1.8e19L; static const __int128 x1_3 = (__int128)1e30L; static const _Bool b1_3 = (_Bool)1e-30L, b2_3 = (_Bool)0.0L;
int main_3(void) { printf("%d %d %d %d %u %u %u %ld %ld %ld %llu %llu %llx %d %d\n", c1_3, c2_3, c3_3, c4_3, u1_3, u2_3, u3_3, l1_3, l2_3, l3_3, ull_3, ul2_3, (unsigned long long)(x1_3 >> 32), b1_3, b2_3); return 0; }
struct S_4 { int a_4 : 9; int b_4; _Bool c_4; char d_4; }; struct S_4 s1_4 = {{85.0}, {2.5}, {0.5}, {65.5}}; static struct S_4 s2_4 = {85.0, 2.5, 0.5, 65.5};
struct R_4 { double d_4[2]; int k_4 : 9; }; struct R_4 r1_4 = {{1.0}, {2.0}}; struct R_4 r2_4[] = {{{1.5}, {7.0}, 3}, {2.5, 3.5, 9.0}};
int main_4(void) { struct S_4 t_4 = {{85.0}, {2.5}, {0.5}, {65.5}}; struct R_4 u_4 = {{1.0}, {9.75}}; printf("%d %d %d %d\n", s1_4.a_4, s1_4.b_4, s1_4.c_4, s1_4.d_4); printf("%d %d %d %d\n", s2_4.a_4, s2_4.b_4, s2_4.c_4, s2_4.d_4); printf("%d %d %d %d\n", t_4.a_4, t_4.b_4, t_4.c_4, t_4.d_4); printf("%d %d %d %d\n", r1_4.k_4, r2_4[0].k_4, r2_4[1].k_4, u_4.k_4); return 0; }
int main(void) { printf("1: "); printf(" = %d\n", main_1()); printf("2: "); printf(" = %d\n", main_2()); printf("3: "); printf(" = %d\n", main_3()); printf("4: "); printf(" = %d\n", main_4()); return 0; }
