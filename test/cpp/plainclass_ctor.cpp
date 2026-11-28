struct S { int a; };
struct K { K(S) {} };
int main() {
  K k(3);
  (void)k;
  return 0;
}
