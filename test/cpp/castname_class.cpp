struct S { int v; };
struct C { typedef double D; };
int main() {
  S s{1};
  return (int)static_cast<C::D>(s);
}
