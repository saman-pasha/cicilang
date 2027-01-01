int __attribute__((ms_abi)) f(int);
int (*p)(int) = f;
int (__attribute__((ms_abi)) *q)(int) = f;
void g(int (*c)(int));
typedef int (__attribute__((ms_abi)) *mt)(int);
int k(int);
mt r = k;
mt ret() { return k; }
int main() {
  int (*x)(int);
  x = f;
  g(f);
  g(q);
  mt y = k;
  return p == q;
}
