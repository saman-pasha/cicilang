struct S { int a; };
int main() {
  S s{1};
  long k = static_cast<long>(s);
  return (int)k;
}
