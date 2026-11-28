struct S { int a; };
struct T { int b; };
int main() {
  S s{1};
  T t = s;
  (void)t;
  return 0;
}
