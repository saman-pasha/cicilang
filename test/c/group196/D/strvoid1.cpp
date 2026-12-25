void f(void *); void g(const void *); void h(char *);
int main() { void *p = "a"; const void *q = "b"; g("c"); p = "d";
  f("e");
  const char *s = "f"; return p && q && s; }
