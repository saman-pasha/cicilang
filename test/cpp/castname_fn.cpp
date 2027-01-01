struct S { int v; };
S f() { return S{1}; }
typedef int I;
int main() {
  return I(f());
}
