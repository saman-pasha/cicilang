int main() {
  unsigned x = 5; double d = 1.0; int i = 3; char *p = nullptr; (void)p; (void)d; (void)i; (void)x;
  i = __builtin_isgreater(i, i);
  return 0;
}
