struct S { int a; };
struct K { K(S) {} };
int main() {
  K k = K(3);
  (void)k;
  return 0;
}
