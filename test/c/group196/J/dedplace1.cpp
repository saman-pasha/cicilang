template <class T> auto f(T k) {
  int *p = k;
  return 1;
}
struct S { template <class T> auto m(T k) {
  int *p = k;
  return 1;
} };
int main() {
  int *q = 3;
  f(3);
  int *r = 4;
  S().m(3);
  int *s = 5;
}
