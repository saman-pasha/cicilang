struct S {
  int m = 1;
  int f() {
    auto l = [this]() {
      auto k = []() {
        return m;
      };
      return k();
    };
    return l();
  }
};
int main() { S s; return s.f(); }
