int f1(int a) {
  if (a) {
    return 1;
  return 0;
}
static int f2(int b) { return b; }
int f3(int b) { return f2(b); }
int main(void) { return f3(1); }
