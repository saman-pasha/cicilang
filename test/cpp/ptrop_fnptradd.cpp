int f() { return 1; }
int main() {
  int (*g)() = f;
  return (g + 1) != 0;
}
