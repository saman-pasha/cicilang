// a function, a member function and a lambda whose deduced result names what nothing declares (1.6.214)
auto lambda_of(int n) {
  return [n]() { return zz; };
}
auto lambda_kept(int n) {
  auto l = [n]() { return zz; };
  return l;
}
auto called(int n) {
  return [n]() { return zz; }();
}
auto value(int n) {
  return zz;
}
auto call(int n) {
  return zz(n);
}
auto other(int n) {
  int k = zz;
  return k + n;
}
struct S {
  auto made(int n) {
    return [n]() { return zz; };
  }
  auto got(int n) {
    return zz;
  }
  auto told(int n) {
    yy;
    return n;
  }
  auto operator+(int n) {
    return [n]() { return zz; };
  }
  static auto stat(int n) {
    return [n]() { return zz; };
  }
};
int uses(S s) { return s.got(1); }
int asks() { return value(1); }
int keeps() { return call(1); }
void drops(S s) {
  value(2);
  int k = s.got(1) + 1;
}
int beside(int n) {
  auto l = [n]() { return zz; };
  return l() + yy;
}
int joined() {
  nosuch a = 1;
  int k = a + yy;
  return k;
}
int main() { return 0; }
