struct Q { int &r; };
struct Z { int a; Q q; };
int main() {
  Z z{};
  return z.a;
}
