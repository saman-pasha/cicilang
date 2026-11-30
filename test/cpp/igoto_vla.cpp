int main(void) {
  int n = 3;
  void *t = &&in;
  goto *t;
  {
    int a[n];
  in:
    a[0] = 1;
    return a[0];
  }
}
