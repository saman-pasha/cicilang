struct C1 { operator const char *() const; };
struct C5 { operator char *(); };
void t(C1 a, const C5 e) {
  void *p = a;
  void *q = e;
  int i = a;
  char *c = e;
}
