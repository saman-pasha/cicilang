int f(int x, char **a, char *const *b, const char *const *c) {
  extern _Thread_local int q;
  return _Generic(a, char **: 1, char *const *: 2, const char **: 3) + _Generic(b, char **: 1, char *const *: 2) * 10 + _Generic(c, const char **: 1, const char *const *: 4, default: 0) * 100 + _Generic(&a, char ***: 1, default: 0) * 1000;
}
int g(char **a) { return _Generic(a, char *const *: 1, default: 0) + _Generic(a, char **: 1, char **: 2); }
enum E { A }; int h(enum E *const *p) { return _Generic(p, unsigned **: 1, unsigned *const *: 2); }
int main(void) { return 0; }
