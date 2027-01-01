// a use of another tag's kind goes on as the first's (1.6.196)
struct S { int a; };
union S { int b; };
int f(void) {
  union S { int c; } x;
  x.c = 1;
  {
    struct S y;
    y.c = 2;
    enum S z;
  }
  return 0;
}
int main(void) { return 0; }
