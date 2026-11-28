struct M { ~M() {} int v; };
union U { M m; int i; };
int main() {
  U u;
  (void)u;
  return 0;
}
