struct P { int a; };
template <class T> struct Q { T v; };
struct C { typedef int V; struct N {}; static int s; int m; };
enum E { X };
typedef int I;
int g(int);
int main() {
  int x = P;
  int y = Q;
  g(P);
  int e = C::V;
  int n = 1 + C::N;
  int h = Q<int>;
  int k = I;
  int z = E;
  int w = P + E;
  return !P;
}
int f() { struct L { int a; }; int x = L; typedef int J; int y = J; using K = C; return K; }
int f2() { return C::m; }
