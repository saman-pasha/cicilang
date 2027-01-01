constexpr int f(int a) { return 1 / a; }
int main() {
  constexpr int c4 = f(0);
  return c4;
}
