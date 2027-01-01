struct S { int a; };
typedef int *IP;
typedef long L;
int main() {
  S s{1};
  IP q = reinterpret_cast<IP>(s);
  return q != 0;
}
