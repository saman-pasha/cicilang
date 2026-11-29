template <class T> void f(const T *p) {
  *p = 3;
}
int main() { int a = 0; f(&a); return 0; }
