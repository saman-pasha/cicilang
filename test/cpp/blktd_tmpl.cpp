template <class T> int f() {
  typedef T *TP;
  TP p = 2.5;
  return p ? 0 : 1;
}
int main() { return f<int>(); }
