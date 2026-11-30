int f(int x) {
  switch (x) {
  case 1: continue;
  }
  return 0;
}
int main(void) { return f(1); }
