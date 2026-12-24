// A CONSTRUCTION THAT NO CONSTRUCTOR TAKES, TEMPLATES AMONG THEM (1.6.207): the notes of the candidates with clang++'s
struct T { T(int, int); template <class U> T(U *, U *); int v; };
struct V { template <class U> V(U *); template <class U, class W> V(U, W *); V(int, int, int); };
int main() {
  T t(1);
  V v(1);
  V w(1, 2);
  return 0;
}
