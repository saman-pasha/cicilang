int main() {
  unsigned x = 5; double d = 1.0; int i = 3; char *p = nullptr; (void)p; (void)d; (void)i; (void)x;
  __builtin_prefetch(p, 0, 1, 2);
  return 0;
}
