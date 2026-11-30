int main() {
  int r = 0;
  goto in;
  if (r) {
    int a = 4;
  in:
    r = 2;
  }
  return r;
}
