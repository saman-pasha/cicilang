// a braced new's and a braced constructor's items that narrow (1.6.196; [dcl.init.list]/7)
struct P { int a; signed char b; };
struct Q { signed char a; Q(signed char x) : a(x) {} };
int n = 3;
Q g{n};
int main() {
  P *a = new P{n, n};
  signed char *b = new signed char[2]{1,
    (signed char)n}, *c = new signed char[2]{1,
    n};
  Q d{n};
  Q *e = new Q{n};
  P *f = new P[2]{ { 1, 2 }, { n, n } };
  return 0;
}
