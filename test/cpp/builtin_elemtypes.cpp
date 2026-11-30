int main() {
  unsigned x = 5; double d = 1.0; int i = 3; char *p = nullptr; (void)p; (void)d; (void)i; (void)x;
  d = __builtin_elementwise_max(i, d);
  return 0;
}
