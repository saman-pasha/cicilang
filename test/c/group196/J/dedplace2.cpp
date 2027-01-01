auto c = [](auto k) {
  int *p = k;
};
struct S { void f() { auto d = [](auto k) {
 int *p = k; }; d(2.5); } };
int main() {
  c(3);
  S().f();
}
