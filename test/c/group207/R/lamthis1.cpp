// A GENERIC LAMBDA'S BODY THAT NEEDS A `THIS' IT DID NOT CAPTURE, AND ITS CALLS (1.6.219)
struct S { int m = 1; int g() { return m; }
  int f() {
    auto l = [](auto x) {
      return x + g();
    };
    return l(2);
  }
  int f5() {
    auto l = [](auto x) { return this->m + x; };
    int k = l(2);
    return k + l(3);
  }
};
int main() { S s; return s.f(); }
