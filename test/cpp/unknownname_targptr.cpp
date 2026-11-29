template <class T> struct B { T t; };
int main() {
  B<U *> b;
  (void)b;
  return 0;
}
