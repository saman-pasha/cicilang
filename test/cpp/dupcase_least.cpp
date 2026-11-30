int f(int e) {
  switch (e) {
  case 2: return 0;
  case 1: return 1;
  case 2: return 2;
  case 1: return 3;
  default: return 0;
  }
}
int main(void) { return f(1); }
