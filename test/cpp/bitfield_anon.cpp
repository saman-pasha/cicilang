struct S {
  struct { int a; } u;
  struct { int b; } v : 3;
};
int main(void) { return 0; }
