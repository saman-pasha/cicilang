struct Task { struct promise_type { }; };
Task a() {
  int k = 1;
  co_return;
}
Task b() { co_await 1; co_return; }
int main() { co_return 1; }
