struct Q { int &r; };
struct Z { int a; Q q; };
int main() {
  Z z{1, {}};
  return z.a;
}
