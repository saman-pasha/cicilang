struct S { int a; };
static int *pick(S s) {
  return s;
}
int main() {
  return pick(S{1}) != 0;
}
