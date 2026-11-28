struct X { X() = delete; int a; };
int main() {
  X *p = new X();
  int a = p->a;
  delete p;
  return a;
}
