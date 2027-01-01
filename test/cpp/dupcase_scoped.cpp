enum class E { A, B };
int f(E e) {
  switch (e) {
  case E::A: return 1;
  case E::A: return 2;
  default: return 0;
  }
}
int main() { return f(E::B); }
