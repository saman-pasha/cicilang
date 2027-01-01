int f(int x) {
  if (x) goto b;
  goto a;
  return 0;
}
int main(void) { return f(1); }
