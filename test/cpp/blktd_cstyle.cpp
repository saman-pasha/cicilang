struct S { int v; };
int main() {
  typedef long L;
  S s{1};
  return (int)(L)s;
}
