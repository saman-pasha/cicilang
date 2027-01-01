template <int N> int f() {
  int z = 0;
  alignas(N) int a = 1;
  return a + z;
}
int main() { return f<8>() +
  f<3>(); }
