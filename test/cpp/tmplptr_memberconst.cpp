struct A { template <class T> int g(T *, int *p) { return *p; } };
int main() {
  A a; const int c = 3; int x = 0;
  return a.g(&x, &c);
}
