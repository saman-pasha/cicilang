int main(void) {
  int r = 0;
  goto in;
  {
    int a = 4;
  in:
    r = 2;
  }
  return r;
}
