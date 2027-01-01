struct S { int a; };
static void h(const S &) {}
int main() {
  h(3);
  return 0;
}
