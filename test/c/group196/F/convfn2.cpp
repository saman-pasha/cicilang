struct A { operator int *(); explicit operator double *() const; };
struct D : A {
  operator char *();
};
int f(D d) {
  int x = d;
  return d;
}
auto gen = [](auto x) { return x; };
int y = [](int k) { return k; };
int main() { int z; z = f; }
