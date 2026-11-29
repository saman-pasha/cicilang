template <class T> int f(T *p, long *q) {
  return (int)(p - q);
}
int main() { int a = 1; long b = 2; return f(&a, &b); }
