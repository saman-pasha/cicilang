enum { G1, G2 };
enum class E { X };
int main() {
  E e = G2;
  return (int)e;
}
