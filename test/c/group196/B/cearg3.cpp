/* the same in initializers that the run time makes, and an operator over two of them (1.6.196) */
constexpr int f8(signed char c) { return c; }
constexpr int two(signed char a, short b) { return a + b; }
int main(int argc, char **) {
  const int q = f8(300) + argc;
  const int w = f8(300) + f8(301);
  const int v = two(300, 1) - f8(302);
  constexpr int u = f8(300 - 100) + f8(201);
  return q + w + v + u;
}
const int gw = f8(300) + f8(301);
