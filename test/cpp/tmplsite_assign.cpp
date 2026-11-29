template <class T> int g(T a) {
  int *p = 0;
  p = a;
  return p ? 1 : 0;
}
int main() { return g(1.5); }
