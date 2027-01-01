template <class T> int g(T *, int *p) { return *p; }
int main() {
  long l = 3; int x = 0;
  return g(&x, &l);
}
