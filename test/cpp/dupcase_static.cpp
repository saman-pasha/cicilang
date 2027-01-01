struct S { static const int k = 3; };
int f(int e) {
  switch (e) {
  case 3: return 1;
  case S::k: return 2;
  default: return 0;
  }
}
int main() { return f(1); }
