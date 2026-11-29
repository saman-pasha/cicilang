struct S { int v; };
int main() {
  typedef S SS;
  SS s = 3;
  return s.v;
}
