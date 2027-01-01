struct K { int v; K(int x) : v(x) {} friend int look(const K &); };
int main() {
  K k(4);
  int a = look(k);
  return a + look(7);
}
