namespace n { enum E { A, B }; }
int f(int e) {
  switch (e) {
  case n::A: return 1;
  case 0: return 2;
  default: return 0;
  }
}
int main() { return f(1); }
