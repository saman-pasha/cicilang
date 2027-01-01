struct M { M() {} int v; };
struct H { union N { M m; int i; } n; };
int main() {
  H h;
  (void)h;
  return 0;
}
