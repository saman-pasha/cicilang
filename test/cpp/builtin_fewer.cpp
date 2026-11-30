int main() {
  unsigned x = 5; double d = 1.0; int i = 3; char *p = nullptr; (void)p; (void)d; (void)i; (void)x;
  x = __builtin_rotateleft32(x);
  return 0;
}
