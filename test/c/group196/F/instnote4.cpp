struct R { int q; };
template <class T> int f(R r) { T *p = r; return 0; }
int main() {
  R r;
  return f<int>(r);
}
