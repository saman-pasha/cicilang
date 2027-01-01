// a closure's body goes on after an error (1.6.214)
struct S { int a; int *b; };
int f1(int p, int *q) {
  auto l1 = [=]() mutable {
    int a = nosuch1;
    int b = nosuch2;
    return 1; };
  auto l2 = [=]() mutable {
    S &r = q;
    int b = nosuch3;
    return 1; };
  auto l3 = [=]() mutable {
    int b = nosuch3;
    S &r = q;
    double &d = p;
    return 1; };
  auto l4 = [=]() mutable {
    int *b = p;
    int *c = 1.5;
    return 1; };
  auto l5 = [](int w) {
    int &&b = w;
    int &&c = w;
    return 1; };
  auto l6 = [](int w) -> int {
    int &&b = w;
    int &&c = w;
    return 1; };
  return 0;
}
