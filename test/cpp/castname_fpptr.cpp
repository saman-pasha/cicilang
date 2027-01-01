struct C { typedef int *P; };
int main() {
  double d = 2.5;
  return static_cast<C::P>(d) ? 0 : 1;
}
