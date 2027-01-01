extern "C" int printf(const char *, ...);
int main() {
  enum E { A };
  struct L { int f(E) { return 1; } int f(int) { return 2; } };
  printf("%d\n", L().f(A));
}
