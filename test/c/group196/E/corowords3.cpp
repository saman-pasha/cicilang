struct Task { int k; };
Task f() {
  co_return;
}
void g() {
  co_return;
}
int h() {
  co_return 1;
}
void i() {
  co_await 1;
  co_yield 2;
}
int main() { return 0; }
