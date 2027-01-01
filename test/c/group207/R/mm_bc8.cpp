template <class T> void f(T); void f(int *, int);
void t() {
  f({1});
}
