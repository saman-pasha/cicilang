struct S { int a; };
int main() {
  S s{1};
  long k = (long) s;
  return (int)k;
}
