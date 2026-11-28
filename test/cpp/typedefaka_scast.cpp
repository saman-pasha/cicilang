struct S { int a; };
typedef long L;
int main() {
  S s{1};
  L k = (L) s;
  return (int)k;
}
