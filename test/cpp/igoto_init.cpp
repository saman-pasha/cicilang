int main() {
  void *t = &&in;
  goto *t;
  int a = 4;
in:
  return 0;
}
