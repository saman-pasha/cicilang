struct Q { int &r; };
struct Z { int a; Q q; };
int main() {
  Z *p = new Z{1};
  int a = p->a;
  delete p;
  return a;
}
