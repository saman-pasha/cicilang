struct S { int v; };
int main() {
  typedef int I;
  S s{1};
  return static_cast<I>(s);
}
