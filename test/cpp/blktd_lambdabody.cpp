int main() {
  auto f = []() { typedef int *IP; IP p = 2.5; return p ? 0 : 1; };
  return f();
}
