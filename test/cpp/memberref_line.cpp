struct S { void m(int &x) { x = 1; } };
int main() {
  S s;
  s.m(0);
  return 0;
}
