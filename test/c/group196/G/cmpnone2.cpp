struct E {
  auto operator<=>(const E &) const = default; };
struct P { int a; bool operator==(const P &) const = default; };
int main() { return 0; }
