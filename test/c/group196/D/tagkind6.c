struct S { int a; };
int main(void) {
  int x = sizeof(union S);
  return x;
}
