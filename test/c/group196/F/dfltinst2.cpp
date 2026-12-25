template <class T> struct U { int f(T &r = 5) { return r; } int g(const T &r = 5) { return r; } U(int, T &r = 7) {} };
template <class T> int k(T &r = 5) { return r; }
int main() {
  U<int> u(1);
  int a = u.f();
  a += u.g();
  return k<int>();
}
