int f(const char *s) {
  char c = 300;
  long v = strtol(s, 0, 10);
  char d = 301;
  return c + d + (int)v;
}
int g(void) { char e = 302; return e; }
int main(void) { return f("1") + g(); }
