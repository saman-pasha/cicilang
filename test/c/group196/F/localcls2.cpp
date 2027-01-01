struct D { D() = delete; D(int); };
void f() {
  struct V { int k;
    D g;
  };
  struct W { const int k; W(int); };
  V v;
  W w;
  W x = 1.5f;
  W y("a");
}
int main() { return 0; }
