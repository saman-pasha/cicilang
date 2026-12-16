namespace N {
  enum { A, B };
}
enum class E { X };
int main() {
  E e = N::A;
  return (int)e;
}
