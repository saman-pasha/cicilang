// an array's move and a cast to a reference to it: xvalues, for an overload, a template, a subscript, a range-for and a pointer (1.6.218)
#include <utility>
extern "C" int printf(const char *, ...);
int which(int (&)[3]) { return 1; }
int which(int (&&)[3]) { return 2; }
int which(const int (&)[2]) { return 3; }
template <class T, unsigned long N> int last(T (&&a)[N], int) { return a[N - 1]; }
template <class T, unsigned long N> int given(T (&&a)[N]) { return last(std::move(a), 1); }
int first(int *p) { return p[0]; }
struct A { int v[3]; A() : v{4, 5, 6} {} A(A &&o) { for (int i = 0; i < 3; i++) v[i] = std::move(o.v)[i]; } A &operator=(A &&) = default; };
int main() {
  int a[3] = {1, 2, 3}, b[2][2] = {{1, 2}, {3, 4}}, t = 0; const int c[2] = {7, 8};
  printf("%d %d %d %d\n", which(a), which(std::move(a)), which(static_cast<const int (&&)[2]>(c)), which(c));
  printf("%d %d %d\n", given<int>({1, 2, 3}), first(std::move(a)), std::move(a)[1]);
  int (&&r)[3] = static_cast<int (&&)[3]>(a); r[1]++; int *p = std::move(a);
  for (int x : std::move(a)) t += x;
  printf("%d %d %d %d\n", r[1], static_cast<int (&&)[2][2]>(b)[1][0], p[2], t);
  A x, y(std::move(x)), z; z = std::move(y); printf("%d %d\n", y.v[1], z.v[2]);
}
