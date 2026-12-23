int k; const int kk; int g(void);
enum { F1 = k };
enum { F2 = g() };
enum { F3 = 1.5 };
void f(int p) { const int q = p; int r = 3; const int s; static int t = 3; const int *pp = &q;
  enum { A = q };
  enum { B = p };
  enum { C = r + 1 };
  enum { D = s };
  enum { E = t };
  enum { G = g() };
  enum { H = *pp };
  enum { I = 1.5 };
  enum { J = undecl };
  int b = A + B;
}
enum { F4 = k + sizeof(int[(1, 2)]) };
enum { F5 = 1, F6 = 2.5f };
int main(void) { return 0; }
