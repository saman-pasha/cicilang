struct S { int a; };
typedef int *IP;
int main() {
  S s{1};
  IP p = s;
  return p != 0;
}
