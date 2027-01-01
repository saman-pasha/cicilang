template <class T> struct B { T t; };
int main() {
  int x = 1;
  B<x *> b;
  return 0;
}
