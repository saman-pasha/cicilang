template <class T> void f(const T &x) {
  x = 1;
}
int main() { int a = 0; f(a); return 0; }
