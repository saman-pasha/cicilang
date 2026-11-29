struct S { int *m; };
int main() {
  typedef double D;
  D d = 1.5;
  S s{d};
  return s.m ? 0 : 1;
}
