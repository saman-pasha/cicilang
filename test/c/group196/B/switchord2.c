int g(void);
void f(int p) {
  struct T1 { int x : p; };
  int q = "a";
  switch (p) { case 1: break;
    case 1.5: break; }
  { int k = "b"; }
}
