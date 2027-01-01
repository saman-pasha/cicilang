int f(int e) {
  switch (e) {
  case true: return 0;
  case 1: return 1;
  default: return 0;
  }
}
int main() { return f(1); }
