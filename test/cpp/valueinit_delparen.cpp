struct X { X() = delete; int a; };
int main() {
  X x = X();
  return x.a;
}
