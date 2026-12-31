int printf(const char *, ...); int puts(const char *);
#define P1 ()
#define ID1(...) __VA_ARGS__
#define G1(a1) [a1] G2_1 P1 (a1)
#define G2_1() G1
#define S1(...) #__VA_ARGS__
#define X1(...) S1(__VA_ARGS__)
int go1(void) { puts(X1(ID1(ID1(G1(1))))); return 0; }
#define L2(x2) __LINE__
int go2(void) { printf("%d\n", L2(
1
)); return 0; }
#define S3(...) #__VA_ARGS__
#define X3(...) S3(__VA_ARGS__)
#define O3(x3, ...) x3, ##__VA_ARGS__
int go3(void) { puts(X3(O3(1, ))); return 0; }
#define S4(...) #__VA_ARGS__
#define X4(...) S4(__VA_ARGS__)
#define O4(x4, ...) x4, ##__VA_ARGS__
int go4(void) { puts(X4(O4(1, 2))); return 0; }
int go5(void) {
#if __is_identifier(int)
return 1;
#endif
return 0; }
int go6(void) { int n6 = 0;
#if __has_builtin(__builtin_nosuch)
n6 += 1;
#endif
#if __has_builtin(__builtin_bswap32) && __has_builtin(__sync_synchronize)
n6 += 2;
#endif
#if !__is_identifier(_Bool) && __is_identifier(boolean6)
n6 += 4;
#endif
#if __has_builtin(__builtin_operator_new) == 201802L
n6 += 8;
#endif
return n6; }
int go7(void) {
#line __LINE__ "x.c"
printf("%d\n", __LINE__); return 0; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
}
