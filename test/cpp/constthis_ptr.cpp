struct S { int v; int get() { return v; } };
int main() {
  const S *p = nullptr;
  return p->get();
}
