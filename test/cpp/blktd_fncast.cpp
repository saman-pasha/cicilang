struct S { int v; };
int main() {
  typedef int I;
  S s{1};
  return I(s);
}
