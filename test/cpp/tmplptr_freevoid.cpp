template <class T> int g(T *, int *p) { return *p; }
int main() {
  void *v = 0; int x = 0;
  return g(&x, v);
}
