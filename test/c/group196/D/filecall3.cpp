void foo(int);
int bar(const char *);
int g1;
int main() {
  if (g1) { foo(1); } }
  foo(3);
  bar("..");
  foo(g1);
  zap();
  g1 = 3;
  if (g1) foo(2);
  return 0;
}
bar(-1);
int last() { return u1; }
