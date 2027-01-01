struct M { ~M() {} int v; };
struct H { union { M m; int i; }; };
int main() {
  H h;
  (void)h;
  return 0;
}
