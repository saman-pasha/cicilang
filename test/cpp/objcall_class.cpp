struct F { int operator()(int *p) const { return p ? 1 : 0; } };
int main() {
  F f;
  return f(2.5);
}
