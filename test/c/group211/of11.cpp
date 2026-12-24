extern "C" int printf(const char *, ...);
int A = 7;
int main() {
  enum E { A = 1 };
  { extern int A; printf("%d\n", A); }
  printf("%d\n", A);
}
