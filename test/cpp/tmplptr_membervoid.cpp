struct A { template <class T> int g(T *, int *p) { return *p; } };
int main() {
  A a; void *v = 0; int x = 0;
  return a.g(&x, v);
}
