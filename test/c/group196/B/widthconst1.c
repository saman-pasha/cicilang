int k; const int c = 3; int g(void);
struct S1 { int x : k; int ok : c; };
struct S2 { int x : 2.5; };
struct S3 { int x : g(); };
void f(int p) { const int q = p;
  struct T1 { int x : p; };
  struct T2 { int x : 2.5; int y : q; };
  _Static_assert(p, "");
  _Static_assert(q == 1, "");
  switch (p) { case p: break;
    case 1.5: break;
    case q: break;
    case g(): break; }
}
_Static_assert(k, "");
int main(void) { return 0; }
