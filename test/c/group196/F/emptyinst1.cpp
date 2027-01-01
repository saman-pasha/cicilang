// an instance says no word of an empty body, its definition's is said once (1.6.214)
template <class T> int f(T n) { if (n > 0); return 1; }
template <class T> int g(T n) {
  T i = 0;
  for (; i < n; ++i);
    i += 2;
  while (i-- > 0);
  return i;
}
int h(int n) { if (n > 0); int i = 0; while (i++ < n);
    i += 2; return i; }
int main() { return f(1) + f(2L) + g(3) + g(4L) + h(1); }
