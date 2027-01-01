struct M { ~M() {} int v; };
union U { M m; int i; int get() { return i; } };
int main() {
  U u;
  return u.get();
}
