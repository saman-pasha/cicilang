int f(int a, int b) { return a + b; }
int main(void) { int n = f(1, \
  'ab'); \
  n += \
  'cd'; \
  const char *s = \
    "\q"; return n + (s != 0); }
