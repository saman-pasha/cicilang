// two conditionals of one form in a statement of several lines (1.6.196)
struct O { int v; O &operator<<(int) { return *this; } O &operator<<(bool) { return *this; } operator bool() const { return true; } };
int f(int, int, int);
int g(bool a, bool b, bool c) {
  O o{1};
  int r = o << a ? 1 : 2, s =
    o << b ? 1 : 2;
  r = f(o << a ? 1 : 2,
        o << b ? 1 : 2, 3);
  r += (o << a ? 1 : 2) + (o << c ? 4 : 5) +
       (o << b ? 1 : 2);
  return r + s; }
int main() { return 0; }
