int __attribute__((ms_abi)) f(int);
int (*p)(int) = f;
int (__attribute__((ms_abi)) *q)(int) = f;
void g(int (*c)(int));
typedef int (__attribute__((ms_abi)) *mt)(int);
struct S { int (*m)(int); };
int k(int);
mt r = k;
mt ret(void) { return k; }
int main(void) {
  int (*x)(int);
  x = f;
  g(f);
  g(q);
  struct S s = { f };
  s.m = q;
  mt y = k;
  if (y == k) return 1;
  return p == q;
}
int f2(int) __attribute__((regcall));
int (*z)(int) = f2;
int (*z1)(int) = &f2;
void *v = f;
int f(int a);
int __attribute__((sysv_abi)) k(int a);
int k2(int);
int __attribute__((ms_abi)) k2(int);
