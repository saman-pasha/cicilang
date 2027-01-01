int f(int x) {
  switch (x) {
  case 1 ... 3: return 1;
  case 3 ... 5: return 2;
  case 6 ... 8: return 3;
  }
  return zz;
}
int main(void) { return 0; }
