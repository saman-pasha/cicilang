template <class T> void f() {
  const T y = 1;
  y = 2;
}
int main() { f<int>(); return 0; }
