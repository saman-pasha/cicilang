struct M { M() {} int v; };
union U { M m; int i; };
int main() {
  U *p = new U();
  delete p;
  return 0;
}
