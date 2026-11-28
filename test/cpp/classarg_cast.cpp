struct S { int a; };
struct T { int b; };
struct K { K(S) {} };
int main() {
  T t{1};
  K k = K(t);
  (void)k;
  return 0;
}
