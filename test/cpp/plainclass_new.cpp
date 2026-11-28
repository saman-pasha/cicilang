struct S { int a; };
struct K { K(S) {} };
int main() {
  K *p = new K(3);
  delete p;
  return 0;
}
