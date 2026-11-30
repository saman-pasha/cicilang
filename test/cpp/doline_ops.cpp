struct S { int v; };
int f() {
  int n = 0;
  S s{1};
  do {
    n++;
  } while (n < s);
  return n;
}
int main() { return f(); }
